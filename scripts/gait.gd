extends RefCounted
## One turn is two steps. The ground leg moves backwards by the exact
## distance travelled. A Hermite return matches that speed at both joins.
const LENGTH=1.40

static func foot(phase,length=LENGTH):
	var t=fposmod(phase/TAU,1.)
	var step=length*.25
	var z=step-t*length
	var lift=0.
	var pitch=0.
	if t<=.5:
		pitch=-.22*(1.-smoothstep(0.,.11,t))+.39*smoothstep(.34,.5,t)
	else:
		var u=t*2.-1.
		z=-step+2.*step*(smoothstep(0.,1.,u)*(2.)-u)
		lift=.117*pow(sin(PI*u),2)*(.98+.24*cos(PI*u))
		pitch=lerpf(.39,-.22,smoothstep(.2,.92,u))+.18*sin(PI*u)
	return Vector3(z,lift,pitch)

# Use two fixed length segments. The ankle target includes the roll from
# heel to toe, so the sole clears the ground as the trailing foot lifts.
static func solve(up,low,forward,down):
	var knee=acos(clampf((down*down+forward*forward-up*up-low*low)/(2.*up*low),-1.,1.))
	return Vector2(-atan2(forward,down)-atan2(low*sin(knee),up+low*cos(knee)),knee)
