import 'package:flutter/material.dart';

class DemoDish {
  const DemoDish({required this.id, required this.name, required this.description, required this.price, required this.image, required this.category, required this.cook, required this.area, required this.rating, required this.time, this.popular = false});
  final String id, name, description, image, category, cook, area, time;
  final int price;
  final double rating;
  final bool popular;
}
const demoDishes = <DemoDish>[
  DemoDish(id:'tagine',name:'Tajine poulet citron & olives',description:'Poulet beldi, citron confit, olives et sauce maison.',price:58,image:'https://www.pastillabysaida.com/assets/hero-fbR0SwyF.jpg',category:'Tajines',cook:'Khadija B.',area:'Maarif',rating:4.9,time:'35–45 min',popular:true),
  DemoDish(id:'couscous',name:'Couscous du vendredi',description:'Semoule légère, sept légumes et tfaya.',price:65,image:'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&w=1000&q=85',category:'Couscous',cook:'Nadia A.',area:'Bourgogne',rating:5.0,time:'45–55 min',popular:true),
  DemoDish(id:'pastilla',name:'Pastilla au poulet',description:'Feuilletage croustillant, amandes et cannelle.',price:48,image:'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=1000&q=85',category:'Pâtisseries',cook:'Samira E.',area:'Gauthier',rating:4.8,time:'25–35 min'),
  DemoDish(id:'harira',name:'Harira traditionnelle',description:'Tomate, lentilles, pois chiches et coriandre.',price:22,image:'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=1000&q=85',category:'Soupes',cook:'Meryem L.',area:'Aïn Diab',rating:4.9,time:'15–20 min'),
  DemoDish(id:'msemen',name:'Msemen maison (4 pièces)',description:'Feuilleté au beurre beldi, miel à part.',price:25,image:'https://images.unsplash.com/photo-1533089860892-a7c6f0a88666?auto=format&fit=crop&w=1000&q=85',category:'Petit-déjeuner',cook:'Loubna R.',area:'Palmier',rating:4.7,time:'20–30 min'),
  DemoDish(id:'zaalouk',name:'Zaalouk & khobz beldi',description:'Aubergines grillées, tomates et huile d’olive.',price:28,image:'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=1000&q=85',category:'Entrées',cook:'Khadija B.',area:'Maarif',rating:4.9,time:'15–20 min'),
];
