// Both meshes use this shoreline. Waves slide over the inclined wet sand.
float coast_offset(float x){
 return .61*sin(.38*x)+.22*sin(1.11*x)+.08*cos(2.31*x);
}
float waterline(float x,float t){
 return 50.15+coast_offset(x)+.23*sin(1.33*t+.46*x)+.09*sin(2.1*t-.61*x);
}
