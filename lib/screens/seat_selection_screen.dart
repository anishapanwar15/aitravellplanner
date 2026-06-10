import 'package:flutter/material.dart';

class SeatSelectionScreen extends StatefulWidget {
  final String flightTitle;
  const SeatSelectionScreen({super.key, required this.flightTitle});

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final Set<String> _selectedSeats = {};
  final List<String> _occupiedSeats = ['1A', '2C', '5B', '10D', '15A', '18C'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      appBar: AppBar(
        title: Text('Select Seats - ${widget.flightTitle}', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          _buildAircraftHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  _buildSectionLabel('First Class'),
                  _buildSeatGrid(rows: 4, seatsPerRow: 4),
                  const SizedBox(height: 20),
                  _buildSectionLabel('Business Class'),
                  _buildSeatGrid(rows: 6, seatsPerRow: 4, startRow: 5),
                  const SizedBox(height: 20),
                  _buildSectionLabel('Economy'),
                  _buildSeatGrid(rows: 15, seatsPerRow: 4, startRow: 11),
                ],
              ),
            ),
          ),
          _buildLegend(),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildAircraftHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      color: Colors.white,
      width: double.infinity,
      child: const Column(
        children: [
          Icon(Icons.keyboard_arrow_up, color: Colors.blueAccent),
          Text('FRONT OF AIRCRAFT', style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(label.toUpperCase(), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.2)),
    );
  }

  Widget _buildSeatGrid({required int rows, required int seatsPerRow, int startRow = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: seatsPerRow + 1, // +1 for aisle
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: rows * (seatsPerRow + 1),
        itemBuilder: (context, index) {
          if (index % (seatsPerRow + 1) == seatsPerRow ~/ 2) {
            return Center(child: Text('${(index ~/ (seatsPerRow + 1)) + startRow}', style: const TextStyle(color: Colors.grey, fontSize: 10)));
          }

          final rowNum = (index ~/ (seatsPerRow + 1)) + startRow;
          int seatIdx = index % (seatsPerRow + 1);
          if (seatIdx > seatsPerRow ~/ 2) seatIdx--;
          final colLetter = String.fromCharCode(65 + seatIdx);
          final seatId = '$rowNum$colLetter';
          
          final isOccupied = _occupiedSeats.contains(seatId);
          final isSelected = _selectedSeats.contains(seatId);

          return _SeatWidget(
            seatId: seatId,
            isOccupied: isOccupied,
            isSelected: isSelected,
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedSeats.remove(seatId);
                } else {
                  _selectedSeats.add(seatId);
                }
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.withAlpha(30))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _legendItem('Available', Colors.white, Colors.blueAccent.withAlpha(50)),
          _legendItem('Selected', Colors.blueAccent, Colors.blueAccent),
          _legendItem('Occupied', Colors.grey[200]!, Colors.grey[200]!),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color, Color borderColor) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5), border: Border.all(color: borderColor)),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(25.0),
      child: ElevatedButton(
        onPressed: _selectedSeats.isEmpty ? null : () => _showTicket(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 0,
        ),
        child: Text(
          _selectedSeats.isEmpty ? 'Select Your Seat' : 'Book Ticket (${_selectedSeats.join(", ")})',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showTicket(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BoardingPass(
        flight: widget.flightTitle,
        seats: _selectedSeats.toList(),
      ),
    );
  }
}

class _SeatWidget extends StatefulWidget {
  final String seatId;
  final bool isOccupied;
  final bool isSelected;
  final VoidCallback onTap;

  const _SeatWidget({
    required this.seatId,
    required this.isOccupied,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SeatWidget> createState() => _SeatWidgetState();
}

class _SeatWidgetState extends State<_SeatWidget> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.isOccupied ? null : widget.onTap,
        child: AnimatedScale(
          scale: _isHovering && !widget.isOccupied ? 1.1 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: widget.isOccupied
                  ? Colors.grey[200]
                  : widget.isSelected
                      ? Colors.blueAccent
                      : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: widget.isSelected ? Colors.blueAccent : Colors.blueAccent.withAlpha(50),
                width: 1.5,
              ),
              boxShadow: widget.isSelected || _isHovering
                  ? [BoxShadow(color: Colors.blueAccent.withAlpha(50), blurRadius: 8)]
                  : [],
            ),
            child: Center(
              child: Text(
                widget.seatId,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: widget.isOccupied ? Colors.grey : widget.isSelected ? Colors.white : Colors.blueAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardingPass extends StatelessWidget {
  final String flight;
  final List<String> seats;

  const _BoardingPass({required this.flight, required this.seats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FBFF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          const SizedBox(height: 30),
          const Text('YOUR BOARDING PASS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2)),
          const SizedBox(height: 25),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 20)],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.blueAccent,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('FLIGHT', style: TextStyle(color: Colors.white70, fontSize: 10)),
                            Text('EK-202', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        Icon(Icons.airplanemode_active, color: Colors.white.withAlpha(150), size: 30),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('GATE', style: TextStyle(color: Colors.white70, fontSize: 10)),
                            Text('B12', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _ticketInfo('PASSENGER', 'Guest User'),
                            _ticketInfo('SEAT', seats.join(', ')),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _ticketInfo('FROM', 'LHR'),
                            const Icon(Icons.arrow_forward, color: Colors.grey, size: 20),
                            _ticketInfo('TO', flight.substring(0, 3).toUpperCase()),
                          ],
                        ),
                        const SizedBox(height: 40),
                        Row(
                          children: List.generate(15, (index) => Expanded(
                            child: Container(margin: const EdgeInsets.symmetric(horizontal: 2), height: 1, color: Colors.grey[300]),
                          )),
                        ),
                        const SizedBox(height: 30),
                        Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: List.generate(40, (index) => index % 3 == 0 ? Colors.black : Colors.transparent),
                              stops: List.generate(40, (index) => index / 40),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text('BOARDING TIME: 09:15 AM', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.blueAccent,
              minimumSize: const Size(double.infinity, 50),
              side: const BorderSide(color: Colors.blueAccent),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('Download Ticket'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _ticketInfo(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
      ],
    );
  }
}
