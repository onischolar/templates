#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("export_mode",default:"main")
  let face=("Times New Roman",)+latin-serif
  let lead=1.65pt
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let chosen(k)=if named{s(k)}else{s(k+"-blind")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The current Word template uses 0.5-point horizontal rules across every row and grey headers, not a generic three-line table.
  show:oni-figures.with(layout: q => {
    if q.above { q.words; q.captions; v(4pt); q.body }
    else { q.body; block(width:100%,above:4pt,q.captions) }
    if q.note!=none { align(if q.kind==table{right}else{center},text(size:8pt,style:"italic",q.note)) }
    q.footnotes
  })
  set page(paper:"a4",margin:(left:42.5mm,right:42.5mm,top:55mm,bottom:52mm),
    header:context{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
      let n=counter(page).get().first()
      // A running head is intentionally shorter than the full title. Keep whole words, and leave the manuscript title unchanged.
      let running-line(value)=if measure(value).width <= page.width - 85mm { value } else {
        let result=""
        for word in value.split(" ") {
          let next=if result==""{word}else{result+" "+word}
          if measure(next+"…").width>page.width - 85mm{break}
          result=next
        }
        if result==""{"Planning Malaysia"}else{result+"…"}
      }
      if n==1 or calc.odd(n){align(right,[*PLANNING MALAYSIA* \ #emph[Journal of the Malaysian Institute of Planners]])}
      else {align(left,{
        if named and authors.len()>0{running-line(authors.map(a=>a.name).join(", "));parbreak()}
        emph(running-line(if has(m("short_title")){m("short_title")}else{meta.title}))
      })}
    },header-ascent:18%,footer:context align(center,counter(page).display("1")),footer-descent:18%)
  set text(font:face,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(first-line-indent:(amount:15mm,all:false),leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:12.65pt,below:4pt)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,above:12.65pt,below:4pt,[#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)])
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,weight:"regular",style:"italic")
  set table(stroke:(x,y)=>(top:if y==0{0.5pt}else{none},bottom:0.5pt),fill:(x,y)=>if y==0{rgb("#D9D9D9")},inset:(x:3pt,y:2pt),align:(x,y)=>if y==0{center+top}else{left+top})
  show table:set align(center)
  show table.cell:set text(size:9pt)
  show table.cell:set par(leading:1.35pt,spacing:1.35pt,first-line-indent:0pt,justify:false)
  show table.cell.where(y:0):set text(weight:"bold")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,below:if c.position==top{3pt}else{0pt},align(center,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    [#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}:] #c.body]
  }))
  set footnote(numbering:page-footnotes("1"))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation:set block(above:7pt,below:7pt)
  let title-details(contact:true)={
    if has(meta.title){block(width:100%,sticky:true,above:12pt,below:12.65pt,align(center,strong(upper(meta.title))))}
    if named and authors.len()>0{
      block(width:100%,below:12.65pt,align(center,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        strong(authors.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", ",last:[ & ]))
        for (i,u) in units.enumerate(){parbreak();[#super(str(i+1))#emph(u)]}
      }))
      if contact{
        for a in authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
          block(width:100%,above:5pt,text(size:8pt,[\* Corresponding author. Email: #link("mailto:"+a.email,a.email)]))
        }
      }
    }
  }
  let section(label,c,required:false)=if required or has(c){
    heading(numbering:none,label)
    if has(c){c;parbreak()}
  }
  let declare(k,status,empty)=if has(chosen(k)){chosen(k)}else if m(status)=="none"{empty}
  let declarations(required:false,main:false)={
    if named and not main{
      section([Author contributions (CRediT)],s("author-contributions"),required:required)
    }
    if named{section([Acknowledgement],s("acknowledgements"),required:required)}
    section([Funding],declare("funding","funding_status",[No funding was received.]),required:required)
    section(if main{[Disclosure statement]}else{[Competing interests]},declare("competing-interests","conflict_status",[The authors declare no competing interests.]),required:required)
    section([Ethics approval],chosen("ethics"),required:required)
    section([Informed consent],chosen("consent"),required:required)
    section([Data availability statement],chosen("data-availability"),required:required)
    section([AI-use declaration],declare("ai-declaration","ai_status",[No generative AI tools were used.]),required:required)
  }
  let title-page()={
    title-details(contact:false)
    if has(m("short_title")){[Short title: #m("short_title")];parbreak()}
    if named{
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        if aff(a).len()>0{aff(a).join("; ");parbreak()}
        if has(a.at("email",default:"")){[Email: #link("mailto:"+a.email,a.email)];parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
        if a.at("corresponding",default:false){[Corresponding author];parbreak()}
      }
      declarations(required:true)
    }
  }
  let abstracts()={
    if has(s("abstract")){
      block(width:100%,above:8pt,below:8pt,sticky:true,strong[Abstract])
      {set par(first-line-indent:0pt,leading:lead,spacing:lead);s("abstract")}
    }
    let sdg=if has(m("sdg_keywords")){m("sdg_keywords").split(regex("\s*;\s*")).filter(has)}else{()}
    let keys=(meta.keywords_list+sdg).dedup()
    if keys.len()>0{block(width:100%,above:12.65pt,below:12.65pt,[#strong(emph[Keywords:]) #keys.join("; ")])}
  }
  let references()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:1.27cm)
  }
  let appendices() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len()==1 { [Appendix #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement:[Appendix])
    let part(run) = if run.len()>0 { context {
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=a+str(n)
      set figure(numbering:num)
      set math.equation(numbering:n=>[(#num(n))])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    let restart()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    if not parts.any(x=>x.func()==heading and x.depth==1) { heading[ ]; restart() }
    for x in parts {
      if x.func()==heading and x.depth==1 { part(run); run=(); restart(); x }
      else { run.push(x) }
    }
    part(run)
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title-details(contact:false);if named{section([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title-details(contact:false);appendices();section([Supplementary material],s("supplementary"));references()}
  else{
    title-details()
    abstracts()
    if has(s("body")){s("body")}
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    declarations(main:true)
    if named and has(s("author-contributions")){if mode=="complete"{section([Author contributions (CRediT)],s("author-contributions"))}else{block([Author contributions are supplied in the Title page export.])}}
    if named and has(s("cover-letter")){if mode=="complete"{section([Cover letter],s("cover-letter"))}else{block([The cover letter is in its separate export.])}}
    if mode!="complete" and has(s("supplementary")){block(width:100%,[Supporting material is available in the Supplementary material export.])}
    references()
    appendices()
    if mode=="complete"{section([Supplementary material],s("supplementary"))}
  }
}
