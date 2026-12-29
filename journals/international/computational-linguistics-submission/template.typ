#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ], ())
  let blind = meta.is_blind
  let au = if blind { () } else {meta.authors}
  let copy = g("document_spacing", d: "single") == "double"
  let pal = ("Palatino",) + latin-serif
  let lead(z) = if copy { z * 1.4 } else { z * .2 }
  let units(a) = a.at("affiliation_list", default: ()).map(u => u.name).filter(has).dedup()
  let groups = au.map(units).flatten().dedup()
  let unit-num(a) = units(a).map(u => str(groups.position(x => x == u) + 1)).join(",")
  let run = if has(g("running_title")) {g("running_title")} else {meta.title}
  let last(a) = a.name.split(" ").last()
  let author-short = if au.len() == 0 {""} else if au.len() == 1 {last(au.first())} else if au.len() == 2 {au.map(last).join(" and ")} else {last(au.first()) + " et al."}
  set document(title: meta.title, author: au.map(a => a.name))
  set page(width:486pt,height:720pt, margin:(inside:53.7pt,outside:49.5pt,top:64pt,bottom:58pt),
    header-ascent:50%, header: context {
      if counter(page).get().first()>1 {
        set text(font:pal,size:9pt)
        set par(justify:false,first-line-indent:0pt)
        let issue-head = if has(g("volume")) and has(g("issue")) {[Volume #g("volume"), Number #g("issue")]} else {[]}
        if calc.rem(counter(page).get().first(),2)==0 {
          grid(columns:(1fr,1fr),align:(left,right),[Computational Linguistics],issue-head)
        } else {
          grid(columns:(1fr,2fr),align:(left,right),author-short,run)
        }
      }
    },numbering:"1",number-align:right+bottom)
  set text(font:pal,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:18pt,all:false),leading:lead(10pt),spacing:lead(10pt))
  set heading(numbering:"1.1",supplement:[Section])
  show heading: set text(font:pal,size:11pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)): set block(above:12pt,below:5pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)): set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):it=>block(width:100%,sticky:true,[#if it.numbering!=none{numbering("1.",..counter(heading).at(it.location()));h(4pt)}#it.body])
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:3):it=>context strong([#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(4pt)}#it.body. ])
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):h=>emph([#h.body. ])
  show figure.where(kind: table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead(9pt))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead(9pt),justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead(8pt))
  let section(k,name) = if has(s(k)) {heading(numbering:none,outlined:false,name);s(k)}
  let bib() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:9pt,leading:lead(9pt),entry-spacing:lead(9pt),hanging-indent:10pt)}
    else {s("bib_manual")}
  }
  if has(g("article_type")) {block(above:0pt,below:10pt,text(size:12pt,weight:"bold",g("article_type")))}
  block(above:10pt,below:25pt,text(size:16pt,weight:"bold",meta.title))
  if au.len()>0 {
    block(below:12pt,text(size:12pt,au.map(a=>[#a.name#if has(unit-num(a)) {super(unit-num(a))}]).join(", ",last:", and ")))
    set par(first-line-indent:0pt,leading:lead(10pt),spacing:lead(10pt))
    for (i,u) in groups.enumerate() {
      let emails=au.filter(a=>units(a).contains(u)).map(a=>a.at("email",default:"")).filter(has).dedup()
      [#super(str(i+1)) #u]
      if emails.len()>0 {linebreak();emails.join(", ")}
      parbreak()
    }
    let extra = au.filter(a=>units(a).len()==0 and has(a.at("email",default:"")))
    if extra.len()>0 {extra.map(a=>a.email).join(", ");parbreak()}
  }
  if has(g("action_editor")) or has(g("publication_dates")) {
    place(bottom+left,float:true,clearance:6pt,block(width:100%,text(size:8pt,[#if has(g("action_editor")){[Action editor: #g("action_editor"). ]}#g("publication_dates")])))
  }
  if has(s("abstract")) {
    block(above:12pt,below:12pt,{
      set par(first-line-indent:0pt,leading:lead(10pt),spacing:lead(10pt))
      emph(s("abstract"))
    })
  }
  if meta.keywords_list.len()>0 {block(above:3pt,below:6pt,text(size:9pt)[*Keywords:* #meta.keywords_list.join(", ")])}
  oni-run-in-headings(s("body"),levels:(3,4,5,6))
  if has(s("appendix")) {
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        oni-run-in-headings(nodes.slice(start,stop).join(),levels:(3,4,5,6))
      }
    }
  }
  {
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:lead(9pt),spacing:lead(9pt))
    if not blind {section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("author-contributions",[Author Contributions])}
    section("competing-interests",[Competing Interests])
    section("data-availability",[Data Availability])
    bib()
  }
}


