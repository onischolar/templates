#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let rh=rgb("#215868")
  let sec-color=rgb("#31849b")
  let fg=rgb("#4472c4")
  let bg=rgb("#b6dde8")
  let blind=meta.at("is_blind",default:false)
  let team=if blind {()} else {meta.at("authors",default:())}
  let coord=team.at(0,default:(:)).at("name",default:"")
  let title0=meta.at("title",default:"")
  let val(k)=meta.at(k,default:"")
  set document(title:title0,author:())
  set page(paper:"a4", margin:(left:70.85pt,right:70.85pt,top:88.35pt,bottom:70.85pt),
    header-ascent:12.15%,
    header:{
      set text(font:latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt)
      set par(leading:0pt,spacing:0pt)
      table(columns:(91.6pt,262.2pt,99.75pt),rows:(14.45pt,14.5pt,14.4pt),stroke:1pt+white,
        align:left+horizon,inset:(left:5.95pt,right:1pt,y:0pt),fill:bg,
        text(fill:rh,weight:"bold","AAPG 2027"),text(weight:"bold",if val("acronym")=="" {"ACRONYM"} else {val("acronym")}),[PRC],
        text(fill:rh,"Coordinated by :"),coord,if val("duration")=="" {[Duration]} else {val("duration")},
        table.cell(colspan:3,if val("theme")=="" {[Number and title of the chosen scientific theme]} else {val("theme")}))
    },
    footer-descent:34.6%,footer:context align(right,text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,fill:fg,counter(page).display("1"))))
  set text(font:latin-sans,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt)
  set par(justify:false,leading:1.65pt,spacing:7.8pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let head(num, title)=block(above:13pt,below:6pt,sticky:true,{
    set text(size:14pt,weight:"bold",fill:sec-color,top-edge:14pt)
    grid(columns:(35.8pt,1fr),align:(right+top,left+top),pad(right:10pt,num),title)
  })
  align(center,text(size:14pt,weight:"bold",top-edge:14pt,if title0=="" {"Title of the project"} else {title0}))
  head("I.","Context, positioning and objective(s) of the project")
  slots.at("body",default:[])
  head("II.","Partnership (consortium or team)")
  for a in team {
    let unit=a.at("affiliation_list",default:()).map(x=>{
      let en=x.at("name_en",default:"")
      if en=="" {x.at("name",default:"")} else {en}
    }).filter(x=>x!="").dedup().join("; ")
    let nm=a.at("name",default:"")
    block(above:0pt,below:3pt,[#strong(nm)#if unit!="" { [ — #unit] }])
  }
  slots.at("partnership",default:[])
  head("III.","References")
  render-bib(slots.at("bibliography",default:[]))
}
