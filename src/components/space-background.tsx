/** Ambient animated space backdrop shared by every public page. */
export function SpaceBackground(){
  return <div className="space-background" aria-hidden="true">
    <div className="space-stars space-stars-one" />
    <div className="space-stars space-stars-two" />
    <div className="space-nebula" />
    <div className="space-shooting-star" />
  </div>;
}
