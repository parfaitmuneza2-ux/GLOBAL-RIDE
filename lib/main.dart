import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase becomes active after `flutterfire configure` and native setup.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase is not configured yet: $e');
  }
  runApp(const GlobalRideApp());
}

const ink = Color(0xFF090C12);
const surface = Color(0xFF141A24);
const panel = Color(0xFF1C2431);
const gold = Color(0xFFE9BD63);
const muted = Color(0xFF9BA6B5);

class GlobalRideApp extends StatefulWidget {
  const GlobalRideApp({super.key});
  @override
  State<GlobalRideApp> createState() => _GlobalRideAppState();
}
class _GlobalRideAppState extends State<GlobalRideApp> {
  String currency = 'RWF';
  String city = 'Kigali, Rwanda';
  String country = '🇷🇼 Rwanda';
  int points = 120;
  final List<RideBooking> bookings = [];
  void addBooking(RideBooking booking) => setState(() { bookings.insert(0, booking); points += 10; });
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GLOBAL RIDE',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark, surface: surface),
      appBarTheme: const AppBarTheme(backgroundColor: ink, foregroundColor: Colors.white, elevation: 0),
      cardTheme: CardThemeData(color: surface, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        hintStyle: const TextStyle(color: muted),
      ),
    ),
    home: WelcomeScreen(onContinue: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
      AuthScreen(onDone: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>
        MainShell(state: this))))))),
  );
}

class RideBooking {
  final String type, pickup, destination, price, date, status;
  RideBooking(this.type, this.pickup, this.destination, this.price, this.date, {this.status='Request saved · Demo'});
}

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onContinue;
  const WelcomeScreen({super.key, required this.onContinue});
  @override State<WelcomeScreen> createState() => _WelcomeScreenState();
}
class _WelcomeScreenState extends State<WelcomeScreen> {
  final quotes = const [
    'Every great journey begins with a single ride.',
    'The world is wide. Make every journey count.',
    'New places. New stories. One journey at a time.',
    'Where are we going today?',
  ];
  int index = 0;
  Timer? timer;
  @override void initState() { super.initState(); timer = Timer.periodic(const Duration(seconds: 4), (_) { if (mounted) setState(() => index = (index+1)%quotes.length); }); }
  @override void dispose() { timer?.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    body: Stack(children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter,end: Alignment.bottomCenter,colors:[const Color(0xFF252B35),ink,ink])))),
      Positioned(top: -70,right: -80,child: Container(width: 260,height: 260,decoration: BoxDecoration(shape: BoxShape.circle,color: gold.withOpacity(.06)))),
      SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(26,24,26,26), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Icon(Icons.public,color: gold,size:18), SizedBox(width:8), Text('TRAVEL WITHOUT LIMITS',style: TextStyle(color:gold,fontSize:10,letterSpacing:2,fontWeight:FontWeight.w800))]),
        const Spacer(),
        const SuvMark(),
        const SizedBox(height:26),
        const Text('GLOBAL RIDE',style:TextStyle(fontSize:34,fontWeight:FontWeight.w900,letterSpacing:3)),
        const SizedBox(height:7),
        const Text('YOUR WORLD. YOUR RIDE.',style:TextStyle(color:gold,letterSpacing:2,fontSize:11,fontWeight:FontWeight.bold)),
        const SizedBox(height:25),
        AnimatedSwitcher(duration:const Duration(milliseconds:500),child:Text(quotes[index],key:ValueKey(index),textAlign:TextAlign.center,style:const TextStyle(fontSize:19,color:Colors.white70,height:1.5))),
        const Spacer(),
        Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white.withOpacity(.045),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white10)),child:const Row(children:[Icon(Icons.directions_car_filled,color:gold),SizedBox(width:12),Expanded(child:Text('Rides • Stays • Experiences',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w600))),Icon(Icons.arrow_forward_ios,color:muted,size:14)])),
        const SizedBox(height:18),
        SizedBox(width:double.infinity,height:56,child:FilledButton(style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:ink,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16))),onPressed:widget.onContinue,child:const Text('GET STARTED',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.3)))),
        const SizedBox(height:12),
        const Text('A smarter way to move and explore',style:TextStyle(color:muted,fontSize:12)),
      ])))
    ]),
  );
}

class SuvMark extends StatelessWidget {
  const SuvMark({super.key});
  @override Widget build(BuildContext context) => Container(width:270,height:170,decoration:BoxDecoration(color:surface,borderRadius:BorderRadius.circular(30),border:Border.all(color:gold.withOpacity(.45)),boxShadow:[BoxShadow(color:gold.withOpacity(.10),blurRadius:35,spreadRadius:2)]),child:CustomPaint(painter:SuvPainter(),child:const SizedBox.expand()));
}
class SuvPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size s) {
    final glow=Paint()..color=gold.withOpacity(.10)..maskFilter=const MaskFilter.blur(BlurStyle.normal,18);
    canvas.drawOval(Rect.fromCenter(center:Offset(s.width*.5,s.height*.77),width:s.width*.72,height:18),glow);
    final p=Paint()..color=gold..style=PaintingStyle.stroke..strokeWidth=4..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final path=Path()..moveTo(s.width*.12,s.height*.67)..lineTo(s.width*.22,s.height*.55)..lineTo(s.width*.34,s.height*.34)..quadraticBezierTo(s.width*.40,s.height*.28,s.width*.50,s.height*.30)..lineTo(s.width*.72,s.height*.34)..lineTo(s.width*.85,s.height*.54)..lineTo(s.width*.91,s.height*.60)..lineTo(s.width*.89,s.height*.75)..lineTo(s.width*.12,s.height*.75)..close();
    canvas.drawPath(path,p);
    final glass=Paint()..color=gold.withOpacity(.17)..style=PaintingStyle.fill;
    canvas.drawPath(Path()..moveTo(s.width*.37,s.height*.38)..lineTo(s.width*.49,s.height*.38)..lineTo(s.width*.49,s.height*.54)..lineTo(s.width*.27,s.height*.54)..close(),glass);
    canvas.drawPath(Path()..moveTo(s.width*.53,s.height*.39)..lineTo(s.width*.70,s.height*.41)..lineTo(s.width*.79,s.height*.54)..lineTo(s.width*.53,s.height*.54)..close(),glass);
    final wheel=Paint()..color=gold..style=PaintingStyle.stroke..strokeWidth=4;
    canvas.drawCircle(Offset(s.width*.29,s.height*.75),s.width*.075,wheel); canvas.drawCircle(Offset(s.width*.73,s.height*.75),s.width*.075,wheel);
    canvas.drawLine(Offset(s.width*.08,s.height*.91),Offset(s.width*.92,s.height*.91),Paint()..color=gold.withOpacity(.4)..strokeWidth=1);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class AuthScreen extends StatefulWidget {
  final VoidCallback onDone;
  const AuthScreen({super.key,required this.onDone});
  @override State<AuthScreen> createState()=>_AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final contact=TextEditingController();
  String country='🇷🇼 Rwanda';
  bool email=false;
  @override void dispose(){contact.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(),body:SafeArea(child:ListView(padding:const EdgeInsets.all(24),children:[
    const Icon(Icons.verified_user_outlined,color:gold,size:48),const SizedBox(height:18),
    const Text('Welcome aboard',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900)),const SizedBox(height:7),
    const Text('Create your travel account to keep your trips together.',style:TextStyle(color:muted)),
    const SizedBox(height:28),
    const Text('COUNTRY / REGION',style:TextStyle(color:gold,fontSize:10,fontWeight:FontWeight.bold,letterSpacing:1.3)),const SizedBox(height:9),
    DropdownButtonFormField<String>(value:country,decoration:const InputDecoration(prefixIcon:Icon(Icons.flag_outlined)),items:const ['🇷🇼 Rwanda','🇰🇪 Kenya','🇺🇬 Uganda','🇹🇿 Tanzania','🇳🇬 Nigeria','🇿🇦 South Africa','🇫🇷 France','🇬🇧 United Kingdom','🇺🇸 United States','🇯🇵 Japan'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>setState(()=>country=v??country)),
    const SizedBox(height:18),
    SegmentedButton<bool>(segments:const [ButtonSegment(value:false,label:Text('Phone'),icon:Icon(Icons.phone)),ButtonSegment(value:true,label:Text('Email'),icon:Icon(Icons.email_outlined))],selected:{email},onSelectionChanged:(v)=>setState(()=>email=v.first)),
    const SizedBox(height:12),
    TextField(controller:contact,keyboardType:email?TextInputType.emailAddress:TextInputType.phone,decoration:InputDecoration(prefixIcon:Icon(email?Icons.email_outlined:Icons.phone),hintText:email?'name@example.com':'Your phone number')),
    const SizedBox(height:16),
    Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(14)),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.lock_outline,color:gold),SizedBox(width:10),Expanded(child:Text('Prototype sign-in: real SMS/email OTP will be enabled after Firebase Authentication is configured. Never enter payment or sensitive details here.',style:TextStyle(color:muted,fontSize:12,height:1.4)))])),
    const SizedBox(height:22),
    SizedBox(height:54,child:FilledButton(onPressed:()=>showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('Continue in prototype?'),content:const Text('Authentication is a demo right now. You can explore the app, but your identity has not been verified.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('CANCEL')),FilledButton(onPressed:(){Navigator.pop(context);widget.onDone();},child:const Text('CONTINUE'))])),child:const Text('CONTINUE',style:TextStyle(fontWeight:FontWeight.bold,letterSpacing:1)))),
    const SizedBox(height:12),const Center(child:Text('By continuing, you agree to the app terms and privacy notice.',style:TextStyle(color:muted,fontSize:10)))
  ])));
}

class MainShell extends StatefulWidget {
  final _GlobalRideAppState state;
  const MainShell({super.key,required this.state});
  @override State<MainShell> createState()=>_MainShellState();
}
class _MainShellState extends State<MainShell>{
  int selected=0;
  @override Widget build(BuildContext context){
    final s=widget.state;
    final pages=<Widget>[
      HomeScreen(currency:s.currency,city:s.city,points:s.points,onCurrency:(v)=>s.setState(()=>s.currency=v),onCity:(v)=>s.setState(()=>s.city=v),onBook:_book),
      ExploreScreen(city:s.city,onBook:_book),
      BookingsScreen(bookings:s.bookings),
      RewardsScreen(points:s.points),
      ProfileScreen(country:s.country,city:s.city,onSafety:_sos),
    ];
    return Scaffold(body:pages[selected],bottomNavigationBar:NavigationBar(backgroundColor:surface,indicatorColor:gold.withOpacity(.16),selectedIndex:selected,onDestinationSelected:(i)=>setState(()=>selected=i),destinations:const[
      NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home,color:gold),label:'Home'),
      NavigationDestination(icon:Icon(Icons.explore_outlined),selectedIcon:Icon(Icons.explore,color:gold),label:'Explore'),
      NavigationDestination(icon:Icon(Icons.receipt_long_outlined),selectedIcon:Icon(Icons.receipt_long,color:gold),label:'Trips'),
      NavigationDestination(icon:Icon(Icons.stars_outlined),selectedIcon:Icon(Icons.stars,color:gold),label:'Rewards'),
      NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person,color:gold),label:'Profile'),
    ]));
  }
  void _book(String type)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookingDetailScreen(rideType:type,currency:widget.state.currency,city:widget.state.city,onConfirm:(b){widget.state.addBooking(b);setState(()=>selected=2);})));
  void _sos()=>showModalBottomSheet(context:context,backgroundColor:surface,builder:(_)=>const SafetySheet());
}

class HomeScreen extends StatelessWidget{
 final String currency,city; final int points; final ValueChanged<String> onCurrency,onCity; final ValueChanged<String> onBook;
 const HomeScreen({super.key,required this.currency,required this.city,required this.points,required this.onCurrency,required this.onCity,required this.onBook});
 @override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(20,16,20,26),children:[
  Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('GOOD DAY, TRAVELLER ✨',style:TextStyle(color:muted,fontSize:10,letterSpacing:1.4,fontWeight:FontWeight.bold)),SizedBox(height:5),Text('Where to today?',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900))])),PopupMenuButton<String>(initialValue:currency,onSelected:onCurrency,itemBuilder:(_)=>['RWF','USD','EUR','KES','UGX','TZS','NGN','GBP','JPY'].map((v)=>PopupMenuItem(value:v,child:Text(v))).toList(),child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(13)),child:Row(children:[Text(currency,style:const TextStyle(color:gold,fontWeight:FontWeight.bold)),const Icon(Icons.keyboard_arrow_down)])))]),
  const SizedBox(height:20),
  Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF3B3428),Color(0xFF1A202A)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withOpacity(.25))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Icon(Icons.location_on,color:gold,size:17),const SizedBox(width:5),Expanded(child:Text(city,style:const TextStyle(color:Colors.white70,fontWeight:FontWeight.w600))),TextButton(onPressed:()=>_editCity(context,city,onCity),child:const Text('CHANGE'))]),
    const SizedBox(height:10),const Text('YOUR NEXT ADVENTURE',style:TextStyle(color:gold,fontSize:10,letterSpacing:1.5,fontWeight:FontWeight.bold)),const SizedBox(height:6),const Text('Move freely. Explore more.',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:5),const Text('Choose a ride, find a stay, or plan your next stop.',style:TextStyle(color:Colors.white60,fontSize:12)),
    const SizedBox(height:15),Row(children:[const Icon(Icons.stars,color:gold,size:18),const SizedBox(width:6),Text('$points Fuel Points',style:const TextStyle(fontWeight:FontWeight.bold)),const Spacer(),const Text('View rewards  ›',style:TextStyle(color:gold,fontSize:11))])
  ])),
  const SizedBox(height:24),const SectionHeading(title:'Choose your ride',action:'READY WHEN YOU ARE'),const SizedBox(height:12),
  Row(children:[Expanded(child:RideTile(icon:Icons.two_wheeler,title:'Moto',subtitle:'Quick city trips',price:'From 1,000 $currency',onTap:()=>onBook('Moto'))),const SizedBox(width:10),Expanded(child:RideTile(icon:Icons.local_taxi,title:'Taxi',subtitle:'Everyday comfort',price:'From 3,000 $currency',onTap:()=>onBook('Taxi')))]),
  const SizedBox(height:10),RideTile(icon:Icons.directions_car_filled,title:'VIP Lambo Mode',subtitle:'Premium comfort for special journeys',price:'Luxury category · Quote on request',onTap:()=>onBook('VIP luxury ride'),wide:true),
  const SizedBox(height:24),const SectionHeading(title:'Travel smarter',action:'MORE TO EXPLORE'),const SizedBox(height:12),
  Row(children:[Expanded(child:FeatureCard(icon:Icons.hotel,title:'Hotels',subtitle:'Places to stay',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const HotelScreen())))),const SizedBox(width:10),Expanded(child:FeatureCard(icon:Icons.translate,title:'Translate',subtitle:'Chat across languages',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const TranslateScreen()))))]),
  const SizedBox(height:10),Row(children:[Expanded(child:FeatureCard(icon:Icons.people_alt_outlined,title:'Split fare',subtitle:'Share trip costs',onTap:()=>showModalBottomSheet(context:context,backgroundColor:surface,isScrollControlled:true,builder:(_)=>const SplitFareSheet()))),const SizedBox(width:10),Expanded(child:FeatureCard(icon:Icons.download_for_offline_outlined,title:'Offline kit',subtitle:'Save trip essentials',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OfflineScreen()))))]),
  const SizedBox(height:18),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF2C211F),borderRadius:BorderRadius.circular(18)),child:Row(children:[const Icon(Icons.shield_moon_outlined,color:gold,size:26),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Your safety matters',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:3),Text('Keep trusted people in the loop while you travel.',style:TextStyle(color:muted,fontSize:11))])),TextButton(onPressed:()=>showModalBottomSheet(context:context,backgroundColor:surface,builder:(_)=>const SafetySheet()),child:const Text('SAFETY'))]))
 ]));
}
Future<void> _editCity(BuildContext context,String current,ValueChanged<String> save)async{final c=TextEditingController(text:current);final v=await showDialog<String>(context:context,builder:(_)=>AlertDialog(title:const Text('Set your city'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'City, country')),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('CANCEL')),FilledButton(onPressed:()=>Navigator.pop(context,c.text.trim()),child:const Text('SAVE'))]));if(v!=null&&v.isNotEmpty)save(v);}

class SectionHeading extends StatelessWidget{final String title,action;const SectionHeading({super.key,required this.title,required this.action});@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800))),Text(action,style:const TextStyle(color:muted,fontSize:9,letterSpacing:1,fontWeight:FontWeight.bold))]);}
class RideTile extends StatelessWidget{
 final IconData icon;final String title,subtitle,price;final VoidCallback onTap;final bool wide;
 const RideTile({super.key,required this.icon,required this.title,required this.subtitle,required this.price,required this.onTap,this.wide=false});
 @override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(18),border:Border.all(color:gold.withOpacity(.13))),child:Row(children:[Container(width:46,height:46,decoration:BoxDecoration(color:gold.withOpacity(.12),borderRadius:BorderRadius.circular(14)),child:Icon(icon,color:gold,size:26)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14)),const SizedBox(height:3),Text(subtitle,style:const TextStyle(color:muted,fontSize:10)),const SizedBox(height:6),Text(price,style:const TextStyle(color:gold,fontSize:10,fontWeight:FontWeight.bold))])),const Icon(Icons.chevron_right,color:muted)])));
}
class FeatureCard extends StatelessWidget{final IconData icon;final String title,subtitle;final VoidCallback onTap;const FeatureCard({super.key,required this.icon,required this.title,required this.subtitle,required this.onTap});@override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(17),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(17)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:gold,size:25),const SizedBox(height:12),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:3),Text(subtitle,style:const TextStyle(color:muted,fontSize:10))])));}

class BookingDetailScreen extends StatefulWidget{
 final String rideType,currency,city;final ValueChanged<RideBooking> onConfirm;
 const BookingDetailScreen({super.key,required this.rideType,required this.currency,required this.city,required this.onConfirm});
 @override State<BookingDetailScreen> createState()=>_BookingDetailScreenState();
}
class _BookingDetailScreenState extends State<BookingDetailScreen>{
 final pickup=TextEditingController();final destination=TextEditingController();
 @override void initState(){super.initState();pickup.text=widget.city;}
 @override void dispose(){pickup.dispose();destination.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Plan your ride')),body:ListView(padding:const EdgeInsets.all(22),children:[
  Container(height:150,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF34302A),surface]),borderRadius:BorderRadius.circular(22)),child:const Center(child:Icon(Icons.route,color:gold,size:70))),
  const SizedBox(height:20),Text(widget.rideType,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:5),const Text('Tell us where your journey begins.',style:TextStyle(color:muted)),
  const SizedBox(height:22),const Text('PICKUP LOCATION',style:TextStyle(color:gold,fontSize:10,fontWeight:FontWeight.bold)),const SizedBox(height:8),TextField(controller:pickup,decoration:const InputDecoration(prefixIcon:Icon(Icons.my_location,color:gold),hintText:'Pickup location')),
  const SizedBox(height:15),const Text('DESTINATION',style:TextStyle(color:gold,fontSize:10,fontWeight:FontWeight.bold)),const SizedBox(height:8),TextField(controller:destination,decoration:const InputDecoration(prefixIcon:Icon(Icons.location_on_outlined,color:gold),hintText:'Where are you going?')),
  const SizedBox(height:18),Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(15)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('PRICE TRANSPARENCY',style:TextStyle(color:gold,fontWeight:FontWeight.bold,fontSize:10)),SizedBox(height:6),Text('A final fare must be confirmed by a connected transport provider. No payment will be taken in this prototype.',style:TextStyle(color:muted,fontSize:12,height:1.4))])),
  const SizedBox(height:22),SizedBox(height:54,child:FilledButton(onPressed:()=>_confirm(context),child:const Text('SAVE DEMO RIDE REQUEST',style:TextStyle(fontWeight:FontWeight.bold))))
 ]));
 void _confirm(BuildContext context){if(pickup.text.trim().isEmpty||destination.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Please enter pickup and destination.')));return;}final b=RideBooking(widget.rideType,pickup.text.trim(),destination.text.trim(),'Fare pending · ${widget.currency}',DateTime.now().toLocal().toString().substring(0,16));widget.onConfirm(b);showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('Request saved!'),content:const Text('Your demo ride request has been added to Trips. No driver has been dispatched and no payment has been made.'),actions:[FilledButton(onPressed:(){Navigator.pop(context);Navigator.pop(context);},child:const Text('DONE'))]));}
}

class ExploreScreen extends StatelessWidget{
 final String city;final ValueChanged<String> onBook;const ExploreScreen({super.key,required this.city,required this.onBook});
 @override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
  const Text('Explore the world',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:5),Text('Start exploring from $city',style:const TextStyle(color:muted)),
  const SizedBox(height:18),Container(height:235,decoration:BoxDecoration(color:surface,borderRadius:BorderRadius.circular(22),border:Border.all(color:gold.withOpacity(.2))),child:Stack(children:[CustomPaint(painter:MapPatternPainter(),size:Size.infinite),const Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.public,color:gold,size:55),SizedBox(height:10),Text('WORLD EXPLORER',style:TextStyle(letterSpacing:2,fontWeight:FontWeight.bold)),SizedBox(height:5),Text('Live map connection coming next',style:TextStyle(color:muted,fontSize:11))])),const Positioned(left:18,top:18,child:MapPin()),const Positioned(right:34,bottom:30,child:MapPin())])),
  const SizedBox(height:22),const Text('Get around',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:10),
  InfoRow(icon:Icons.two_wheeler,title:'Moto rides',detail:'Fast local journeys',onTap:()=>onBook('Moto')),InfoRow(icon:Icons.local_taxi,title:'City taxis',detail:'Comfortable everyday transport',onTap:()=>onBook('Taxi')),InfoRow(icon:Icons.flight_takeoff,title:'Airport transfers',detail:'Plan your airport pickup',onTap:()=>onBook('Airport transfer')),InfoRow(icon:Icons.directions_car_filled,title:'VIP journeys',detail:'Premium rides on request',onTap:()=>onBook('VIP luxury ride')),
  const SizedBox(height:15),const Text('Explore stays',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const HotelPreview()
 ]));
}
class MapPin extends StatelessWidget{const MapPin({super.key});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(8),decoration:const BoxDecoration(color:gold,shape:BoxShape.circle),child:const Icon(Icons.location_on,color:ink,size:17));}
class MapPatternPainter extends CustomPainter{@override void paint(Canvas c,Size s){final p=Paint()..color=gold.withOpacity(.10)..style=PaintingStyle.stroke..strokeWidth=1;for(int i=1;i<8;i++){c.drawLine(Offset(s.width*i/8,0),Offset(s.width*i/8,s.height),p);c.drawLine(Offset(0,s.height*i/8),Offset(s.width,s.height*i/8),p);}final r=Paint()..color=gold.withOpacity(.5)..strokeWidth=2..style=PaintingStyle.stroke;final path=Path()..moveTo(s.width*.15,s.height*.68)..quadraticBezierTo(s.width*.38,s.height*.1,s.width*.54,s.height*.52)..quadraticBezierTo(s.width*.73,s.height*.85,s.width*.86,s.height*.29);c.drawPath(path,r);}@override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;}

class HotelPreview extends StatelessWidget{const HotelPreview({super.key});@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(top:10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(16)),child:const Row(children:[Icon(Icons.hotel,color:gold,size:30),SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Hotels & stays',style:TextStyle(fontWeight:FontWeight.bold)),Text('Browse stays when provider inventory is connected.',style:TextStyle(color:muted,fontSize:10))]))]));}
class HotelScreen extends StatelessWidget{const HotelScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Hotels & stays')),body:ListView(padding:const EdgeInsets.all(22),children:[const Icon(Icons.hotel,color:gold,size:55),const SizedBox(height:15),const Text('Find your place to stay',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('The hotel discovery experience is prepared for a hotel partner API. Live availability, prices and reservations are not connected yet.',style:TextStyle(color:muted,height:1.5)),const SizedBox(height:20),const InfoRow(icon:Icons.search,title:'Search stays',detail:'Destination, dates and guests'),const InfoRow(icon:Icons.verified_outlined,title:'Trusted booking',detail:'Partner confirmation before payment') ]));}

class BookingsScreen extends StatelessWidget{final List<RideBooking> bookings;const BookingsScreen({super.key,required this.bookings});@override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[const Text('Your trips',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:5),const Text('Keep your journeys in one place.',style:TextStyle(color:muted)),const SizedBox(height:20),if(bookings.isEmpty)const EmptyState(icon:Icons.route,title:'Your next journey starts here',detail:'Ride requests you save will appear here.') else ...bookings.map((b)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(17)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[const Icon(Icons.directions_car,color:gold),const SizedBox(width:8),Expanded(child:Text(b.type,style:const TextStyle(fontWeight:FontWeight.bold))),const Text('DEMO',style:TextStyle(color:gold,fontSize:9,fontWeight:FontWeight.bold))]),const SizedBox(height:12),Text('From  ${b.pickup}',style:const TextStyle(color:muted,fontSize:12)),const SizedBox(height:5),Text('To        ${b.destination}',style:const TextStyle(fontSize:13)),const Divider(height:22,color:Colors.white12),Row(children:[Expanded(child:Text(b.date,style:const TextStyle(color:muted,fontSize:10))),Text(b.price,style:const TextStyle(color:gold,fontWeight:FontWeight.bold,fontSize:11))]),const SizedBox(height:5),Text(b.status,style:const TextStyle(color:muted,fontSize:10))]))) ]));}
class EmptyState extends StatelessWidget{final IconData icon;final String title,detail;const EmptyState({super.key,required this.icon,required this.title,required this.detail});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(25),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(20)),child:Column(children:[Icon(icon,color:gold,size:48),const SizedBox(height:12),Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),const SizedBox(height:6),Text(detail,textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:12))]));}

class RewardsScreen extends StatelessWidget{final int points;const RewardsScreen({super.key,required this.points});@override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[const Text('Fuel Points',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:5),const Text('Every journey can move you closer to a reward.',style:TextStyle(color:muted)),const SizedBox(height:20),Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF59472A),Color(0xFF211F20)]),borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.stars,color:gold,size:34),const SizedBox(height:12),Text('$points',style:const TextStyle(fontSize:42,fontWeight:FontWeight.w900)),const Text('AVAILABLE POINTS',style:TextStyle(color:Colors.white70,fontSize:10,letterSpacing:1.5)),const SizedBox(height:12),const Text('Prototype reward balance. A real rewards ledger will be managed securely by the backend.',style:TextStyle(color:Colors.white70,fontSize:11,height:1.4))])),const SizedBox(height:20),const Text('Ways to earn',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:10),const InfoRow(icon:Icons.directions_car,title:'Complete a ride',detail:'Earn points on eligible completed trips'),const InfoRow(icon:Icons.hotel,title:'Book a stay',detail:'Earn points through participating partners'),const InfoRow(icon:Icons.card_giftcard,title:'Redeem rewards',detail:'Unlock eligible offers when available') ]));}

class ProfileScreen extends StatelessWidget{final String country,city;final VoidCallback onSafety;const ProfileScreen({super.key,required this.country,required this.city,required this.onSafety});@override Widget build(BuildContext context)=>SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[const Text('Your profile',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900)),const SizedBox(height:20),const CircleAvatar(radius:39,backgroundColor:panel,child:Icon(Icons.person,color:gold,size:40)),const SizedBox(height:12),const Center(child:Text('Guest traveller',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold))),const Center(child:Text('Demo profile · Verification not connected',style:TextStyle(color:muted,fontSize:10))),const SizedBox(height:22),InfoRow(icon:Icons.flag,title:'Country / region',detail:country),InfoRow(icon:Icons.location_city,title:'Current city',detail:city),const InfoRow(icon:Icons.verified_user,title:'Account verification',detail:'Firebase phone/email OTP setup pending'),const InfoRow(icon:Icons.payment,title:'Payment methods',detail:'Secure provider checkout integration pending'),InfoRow(icon:Icons.shield,title:'Safety centre',detail:'Trusted contacts and trip sharing',onTap:onSafety),InfoRow(icon:Icons.hub_outlined,title:'Live services',detail:'Firebase OTP • Google Maps • secure checkout',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const LiveServicesScreen()))),const InfoRow(icon:Icons.settings,title:'Preferences',detail:'Language, currency and notifications') ]));}
class InfoRow extends StatelessWidget{final IconData icon;final String title,detail;final VoidCallback? onTap;const InfoRow({super.key,required this.icon,required this.title,required this.detail,this.onTap});@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),child:Material(color:panel,borderRadius:BorderRadius.circular(15),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Padding(padding:const EdgeInsets.all(15),child:Row(children:[Icon(icon,color:gold,size:24),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:3),Text(detail,style:const TextStyle(color:muted,fontSize:11))])),if(onTap!=null)const Icon(Icons.chevron_right,color:muted)])))));}

class SafetySheet extends StatelessWidget{const SafetySheet({super.key});@override Widget build(BuildContext context)=>SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Row(children:[Icon(Icons.shield_outlined,color:gold,size:28),SizedBox(width:10),Text('Safety centre',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold))]),const SizedBox(height:12),const Text('In a live version, SOS can share your trip route, driver and vehicle details, and live location with trusted contacts. This prototype does not send messages or contact emergency services.',style:TextStyle(color:muted,height:1.45)),const SizedBox(height:16),Container(width:double.infinity,padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFF39201F),borderRadius:BorderRadius.circular(14)),child:const Row(children:[Icon(Icons.emergency,color:Colors.redAccent),SizedBox(width:10),Expanded(child:Text('For immediate danger, contact local emergency services directly.',style:TextStyle(fontWeight:FontWeight.w600,fontSize:12)))])),const SizedBox(height:12),SizedBox(width:double.infinity,child:OutlinedButton(onPressed:()=>Navigator.pop(context),child:const Text('CLOSE')))])));}
class SplitFareSheet extends StatefulWidget{const SplitFareSheet({super.key});@override State<SplitFareSheet> createState()=>_SplitFareSheetState();}
class _SplitFareSheetState extends State<SplitFareSheet>{final total=TextEditingController(text:'12000');final people=TextEditingController(text:'3');@override void dispose(){total.dispose();people.dispose();super.dispose();}@override Widget build(BuildContext context){final amount=double.tryParse(total.text)??0;final count=int.tryParse(people.text)??1;final each=count>0?amount/count:0;return SafeArea(child:Padding(padding:EdgeInsets.fromLTRB(22,22,22,MediaQuery.of(context).viewInsets.bottom+22),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Split the fare',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:8),const Text('Estimate how to divide a shared cost. No payments are collected in this demo.',style:TextStyle(color:muted,fontSize:12)),const SizedBox(height:18),TextField(controller:total,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Total amount (RWF)'),onChanged:(_)=>setState((){})),const SizedBox(height:12),TextField(controller:people,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Number of travellers'),onChanged:(_)=>setState((){})),const SizedBox(height:16),Container(width:double.infinity,padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(14)),child:Text('Each person pays approximately ${each.toStringAsFixed(0)} RWF',style:const TextStyle(color:gold,fontWeight:FontWeight.bold))),const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('DONE')))])));}}

class TranslateScreen extends StatefulWidget{const TranslateScreen({super.key});@override State<TranslateScreen> createState()=>_TranslateScreenState();}
class _TranslateScreenState extends State<TranslateScreen>{final message=TextEditingController();String language='Kinyarwanda';String output='Your translated message will appear here.';@override void dispose(){message.dispose();super.dispose();}@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Travel translator')),body:ListView(padding:const EdgeInsets.all(22),children:[const Icon(Icons.translate,color:gold,size:48),const SizedBox(height:12),const Text('Speak across borders',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:6),const Text('A translation interface ready for a translation API.',style:TextStyle(color:muted)),const SizedBox(height:20),DropdownButtonFormField<String>(value:language,decoration:const InputDecoration(labelText:'Translate into'),items:const ['Kinyarwanda','English','French','Swahili','Japanese','Spanish'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>language=v??language)),const SizedBox(height:14),TextField(controller:message,maxLines:4,decoration:const InputDecoration(hintText:'Type a message to your driver...',alignLabelWithHint:true)),const SizedBox(height:12),FilledButton(onPressed:(){setState(()=>output=message.text.trim().isEmpty?'Enter a message first.':'Translation service is not connected yet. Your message is ready to send to the translation API.');},child:const Text('TRANSLATE MESSAGE')),const SizedBox(height:18),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:panel,borderRadius:BorderRadius.circular(15)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('OUTPUT · $language',style:const TextStyle(color:gold,fontSize:10,fontWeight:FontWeight.bold)),const SizedBox(height:9),Text(output,style:const TextStyle(color:Colors.white70,height:1.4))]))]));}

class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});
  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  bool map = false, receipt = false, contacts = false, phrases = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Offline travel kit')),
        body: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Icon(Icons.offline_pin, color: gold, size: 50),
            const SizedBox(height: 12),
            const Text(
              'Prepare before you go offline',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            const Text(
              'Choose essentials to save in a future offline-ready version. This prototype only tracks your selections locally on this screen.',
              style: TextStyle(color: muted, height: 1.4),
            ),
            const SizedBox(height: 18),
            _offlineTile(
              'City map',
              'Map tiles for your destination',
              map,
              (value) => setState(() => map = value),
              Icons.map_outlined,
            ),
            _offlineTile(
              'Booking receipts',
              'Your trip and hotel confirmations',
              receipt,
              (value) => setState(() => receipt = value),
              Icons.receipt_long,
            ),
            _offlineTile(
              'Emergency contacts',
              'Important numbers and trusted contacts',
              contacts,
              (value) => setState(() => contacts = value),
              Icons.contact_phone,
            ),
            _offlineTile(
              'Useful phrases',
              'Saved travel phrases and translations',
              phrases,
              (value) => setState(() => phrases = value),
              Icons.translate,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${[map, receipt, contacts, phrases].where((value) => value).length} of 4 items selected',
                style: const TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _offlineTile(
    String title,
    String detail,
    bool value,
    ValueChanged<bool> change,
    IconData icon,
  ) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(15),
        ),
        child: CheckboxListTile(
          value: value,
          onChanged: (value) => change(value ?? false),
          activeColor: gold,
          checkColor: ink,
          secondary: Icon(icon, color: gold),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            detail,
            style: const TextStyle(color: muted, fontSize: 10),
          ),
        ),
      );
}


// -----------------------------------------------------------------------------
// LIVE INTEGRATION FOUNDATION
// Firebase Phone OTP uses Firebase Authentication.
// Google Maps uses the native Google Maps SDK and device location permission.
// Payments are created by YOUR secure backend; secret keys must never be in APK.
// -----------------------------------------------------------------------------

class LiveServicesScreen extends StatelessWidget {
  const LiveServicesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Connect GLOBAL RIDE')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Bring the app online', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        const Text('These screens connect to real services after you add provider configuration and backend credentials.', style: TextStyle(color: muted, height: 1.45)),
        const SizedBox(height: 20),
        InfoRow(icon: Icons.verified_user, title: 'Firebase phone OTP', detail: Firebase.apps.isNotEmpty ? 'Firebase initialized — test phone verification' : 'Waiting for Firebase project configuration', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FirebaseOtpScreen()))),
        InfoRow(icon: Icons.map, title: 'Google Maps & live location', detail: 'Map, current position and location permission', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveMapScreen()))),
        InfoRow(icon: Icons.account_balance_wallet, title: 'Mobile Money & card checkout', detail: 'Secure hosted checkout through your backend', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SecureCheckoutScreen()))),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15)),
          child: const Text('Security rule: Firebase client configuration and Google Maps public SDK key may be in the Android app with restrictions. Payment provider secret keys, webhook secrets and private API credentials belong ONLY on your backend.', style: TextStyle(color: muted, fontSize: 12, height: 1.5)),
        ),
      ],
    ),
  );
}

class FirebaseOtpScreen extends StatefulWidget {
  const FirebaseOtpScreen({super.key});
  @override State<FirebaseOtpScreen> createState() => _FirebaseOtpScreenState();
}

class _FirebaseOtpScreenState extends State<FirebaseOtpScreen> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  String? verificationId;
  int? resendToken;
  bool busy = false;
  String message = 'Enter a phone number in international format, e.g. +2507XXXXXXXX.';
  @override void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }

  Future<void> sendCode() async {
    if (Firebase.apps.isEmpty) { setState(() => message = 'Firebase is not configured. Run flutterfire configure and add Android Firebase files first.'); return; }
    if (!phone.text.trim().startsWith('+')) { setState(() => message = 'Include the country calling code, e.g. +250...'); return; }
    setState(() { busy = true; message = 'Requesting verification code...'; });
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone.text.trim(),
        forceResendingToken: resendToken,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (mounted) setState(() => message = 'Phone verified successfully.');
        },
        verificationFailed: (FirebaseAuthException e) {
          if (mounted) setState(() => message = 'Verification failed: ${e.message ?? e.code}');
        },
        codeSent: (String id, int? token) {
          if (mounted) setState(() { verificationId = id; resendToken = token; message = 'Code sent. Enter the SMS code below.'; });
        },
        codeAutoRetrievalTimeout: (String id) {
          if (mounted) setState(() { verificationId = id; message = 'Automatic retrieval timed out. Enter the SMS code manually.'; });
        },
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => message = 'Firebase error: ${e.message ?? e.code}');
    } catch (e) {
      if (mounted) setState(() => message = 'Could not start verification: $e');
    } finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> verifyCode() async {
    if (verificationId == null || otp.text.trim().isEmpty) { setState(() => message = 'Request a code and enter it first.'); return; }
    setState(() { busy = true; message = 'Verifying...'; });
    try {
      final credential = PhoneAuthProvider.credential(verificationId: verificationId!, smsCode: otp.text.trim());
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (mounted) setState(() => message = 'Verified! Signed in as ${FirebaseAuth.instance.currentUser?.phoneNumber ?? phone.text}.');
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => message = 'Could not verify code: ${e.message ?? e.code}');
    } finally { if (mounted) setState(() => busy = false); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Phone verification')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const Icon(Icons.sms_outlined, color: gold, size: 50),
      const SizedBox(height: 14),
      const Text('Verify your number', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      const Text('Firebase sends an SMS verification code. SMS quotas, billing and supported countries depend on your Firebase project.', style: TextStyle(color: muted, height: 1.45)),
      const SizedBox(height: 20),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone number', hintText: '+250...')),
      const SizedBox(height: 12),
      SizedBox(height: 50, child: FilledButton(onPressed: busy ? null : sendCode, child: const Text('SEND VERIFICATION CODE'))),
      const SizedBox(height: 18),
      TextField(controller: otp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'SMS verification code')),
      const SizedBox(height: 12),
      SizedBox(height: 50, child: OutlinedButton(onPressed: busy ? null : verifyCode, child: const Text('VERIFY & SIGN IN'))),
      const SizedBox(height: 15),
      if (busy) const Center(child: CircularProgressIndicator()),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)), child: Text(message, style: const TextStyle(color: gold, height: 1.4))),
    ]),
  );
}

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});
  @override State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  GoogleMapController? mapController;
  LatLng current = const LatLng(-1.9441, 30.0619); // Kigali fallback
  bool loading = false;
  String status = 'Showing Kigali until you request your location.';
  Future<void> locate() async {
    setState(() { loading = true; status = 'Checking location permission...'; });
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() => status = 'Location permission was not granted. Showing Kigali.');
        return;
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        setState(() => status = 'Turn on device location to show your position.');
        return;
      }
      final p = await Geolocator.getCurrentPosition();
      final target = LatLng(p.latitude, p.longitude);
      setState(() { current = target; status = 'Your current position is displayed.'; });
      await mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
    } catch (e) {
      setState(() => status = 'Could not get location: $e');
    } finally { if (mounted) setState(() => loading = false); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Live world map')),
    body: Column(children: [
      Expanded(child: GoogleMap(
        initialCameraPosition: CameraPosition(target: current, zoom: 12),
        onMapCreated: (c) => mapController = c,
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
        markers: {Marker(markerId: const MarkerId('user-or-kigali'), position: current, infoWindow: const InfoWindow(title: 'Your map centre'))},
        zoomControlsEnabled: true,
      )),
      Container(width: double.infinity, padding: const EdgeInsets.all(16), color: surface, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(status, style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: loading ? null : locate, icon: const Icon(Icons.my_location), label: Text(loading ? 'LOCATING...' : 'USE MY LOCATION'))),
        const SizedBox(height: 4),
        const Text('Driver markers, routes and dispatch need a live driver/backend feed; this map currently shows your map centre only.', style: TextStyle(color: muted, fontSize: 10)),
      ])),
    ]),
  );
}

class SecureCheckoutScreen extends StatefulWidget {
  const SecureCheckoutScreen({super.key});
  @override State<SecureCheckoutScreen> createState() => _SecureCheckoutScreenState();
}

class _SecureCheckoutScreenState extends State<SecureCheckoutScreen> {
  final amount = TextEditingController(text: '5000');
  String currency = 'RWF';
  String method = 'MTN MoMo';
  bool busy = false;
  String status = 'Checkout opens only after your secure backend is configured.';
  // Supply your own HTTPS backend endpoint at build time. Never put provider
  // secret keys in this Flutter app.
  static const checkoutEndpoint = String.fromEnvironment('PAYMENT_CHECKOUT_ENDPOINT');

  @override void dispose() { amount.dispose(); super.dispose(); }

  Future<void> startCheckout() async {
    final value = double.tryParse(amount.text.trim());
    if (value == null || value <= 0) { setState(() => status = 'Enter a valid amount.'); return; }
    if (checkoutEndpoint.isEmpty) { setState(() => status = 'Backend not configured. Build with --dart-define=PAYMENT_CHECKOUT_ENDPOINT=https://your-domain.com/api/checkout'); return; }
    setState(() { busy = true; status = 'Creating secure checkout session...'; });
    try {
      final user = Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser : null;
      final token = await user?.getIdToken();
      final response = await http.post(
        Uri.parse(checkoutEndpoint),
        headers: {'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'},
        body: jsonEncode({'amount': value, 'currency': currency, 'paymentMethod': method}),
      ).timeout(const Duration(seconds: 25));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Checkout server returned ${response.statusCode}.');
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final url = Uri.tryParse((data['checkoutUrl'] ?? '').toString());
      if (url == null || url.scheme != 'https') throw Exception('Backend did not return a valid HTTPS checkoutUrl.');
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened) throw Exception('Could not open the payment provider page.');
      if (mounted) setState(() => status = 'Secure checkout opened. Confirm payment on the provider page.');
    } catch (e) {
      if (mounted) setState(() => status = 'Checkout unavailable: $e');
    } finally { if (mounted) setState(() => busy = false); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Secure checkout')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const Icon(Icons.lock_outline, color: gold, size: 48),
      const SizedBox(height: 12),
      const Text('Pay securely', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      const Text('Choose a payment method. GLOBAL RIDE asks its backend to create a hosted checkout session; the provider handles card or mobile-money details.', style: TextStyle(color: muted, height: 1.45)),
      const SizedBox(height: 20),
      TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: currency, decoration: const InputDecoration(labelText: 'Currency'), items: const ['RWF','USD','EUR','KES','UGX','TZS','NGN','GBP'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => currency = v ?? currency)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: method, decoration: const InputDecoration(labelText: 'Payment method'), items: const ['MTN MoMo','Airtel Money','M-Pesa','Visa / Mastercard','Bank transfer'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => method = v ?? method)),
      const SizedBox(height: 18),
      SizedBox(height: 52, child: FilledButton.icon(onPressed: busy ? null : startCheckout, icon: const Icon(Icons.verified_user), label: Text(busy ? 'PLEASE WAIT...' : 'CONTINUE TO SECURE PAYMENT'))),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)), child: Text(status, style: const TextStyle(color: gold, height: 1.45))),
      const SizedBox(height: 10),
      const Text('Important: payment success must be confirmed by a signed provider webhook on your backend. Never trust a success screen or client callback alone.', style: TextStyle(color: muted, fontSize: 11, height: 1.45)),
    ]),
  );
}
