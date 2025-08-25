import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:google_fonts/google_fonts.dart';

class CardTenis extends StatelessWidget {
  final String nome;
  final String km;
  final String cor;
  final Function() onclick;

  const CardTenis(
      {super.key,
      required this.nome,
      required this.km,
      required this.cor,
      required this.onclick});

  @override
  Widget build(BuildContext context) {
    String kmi = km;
    try {
      double.parse(kmi);
    } catch (e) {
      kmi = "00.00";
    }

    return GestureDetector(
        onTap: onclick,
        child: SizedBox(
          width: double.infinity,
          height: 110,
          child: Card(
              clipBehavior: Clip.hardEdge,
              color: const Color(0xFF3A3A3A),
              elevation: 3,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20.0))),
              margin: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Container(
                    width: 15,
                    color: colorFromHex(cor),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: Text(nome,
                            style: GoogleFonts.openSansCondensed(
                                textStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold))),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                        child: Text("km: $kmi",
                            style: GoogleFonts.openSansCondensed(
                                textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                            ))),
                      ),
                    ],
                  )
                ],
              )),
        ));
  }
}
