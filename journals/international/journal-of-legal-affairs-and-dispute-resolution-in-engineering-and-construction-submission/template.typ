#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  let numbered=not g("omit_line_numbers",d:false) and mode in ("manuscript","complete")
  set par.line(numbering:if numbered{"1"}else{none},numbering-scope:"document",number-align:right,number-margin:left,number-clearance:10pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):it=>upper(it)
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(style:"normal",weight:"regular")
  show heading.where(level:5):set text(style:"normal",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt)
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let table-body(body)={
    let entries=find-notes(body)
    counter("table-note").update(0)
    {
      show footnote:f=>{counter("table-note").step();context [#metadata(f.location())<table-note-location>#super(numbering("a",counter("table-note").get().first()))]}
      body
    }
    for (i,f) in entries.enumerate(){block(width:100%,above:3pt,[#super(numbering("a",i+1)) #f.body])}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words;p.captions;v(4pt)
      table-body(p.body)
      if p.note!=none{block(p.note)}
    }else{oni-figure-layout(p)}
  })
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:e=>none
  show footnote:f=>{counter("endnote").step();context [#super(str(counter("endnote").get().first()))#metadata((n:counter("endnote").get().first(),body:f.body))<endnote>]}
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}

  let identity()=if named{
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
    for a in people{
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[, #units.join("; ")]}])
      let c=("email","address","phone","orcid","present_address","department","role").map(k=>a.at(k,default:"")).filter(has)
      if c.len()>0{block(c.join("; "))}
    }
    let a=people.find(p=>p.at("corresponding",default:false) and has(p.at("email",default:"")))
    if a==none{a=people.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Corresponding author: #a.name, #a.email])}
    section("Contact details","contact-details")
  }
  let abstract()={
    if present("abstract"){heading[Abstract];s("abstract");parbreak()}
    if has(g("practical_applications")){heading[Practical Applications];g("practical_applications");parbreak()}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let appendix()=if present("appendix"){context{
    let h=counter(heading).get();counter(heading).update(0)
    set heading(numbering:"I.1",supplement:[Appendix])
    show heading.where(level:1):x=>context block(width:100%,sticky:true,[#strong[Appendix #numbering("I",counter(heading).at(x.location()).first())]#linebreak()#x.body])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Additional material]}
    c;counter(heading).update(h)
  }}
  let capture(body,source-only:false)={ 
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==image{[is supplied separately; caption at end.]}else{[appears at the end of the manuscript.]}])}
      }else if not source-only{f}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:[],supplement:"Fig.",alt:i.at("alt",default:none)))<submission-art>])
      if not source-only{block([Uncaptioned illustration is supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:"Table",alt:none))<submission-art>#if not source-only{block([Uncaptioned table appears at the end of the manuscript.])}])
    if source-only{
      set heading(outlined:false,bookmarked:false)
      show text:none;show raw:none;show quote:q=>q.body;show line:none;show heading:none;show ref:none
      show math.equation:none;show footnote:none;show list:none;show enum:none;show parbreak:none;show pagebreak:none
      body
    }else{body}
  }
  let deferred(kind,artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if not artwork and kind==image and rows.len()>0{pagebreak(weak:true);heading[Figure Captions]}
    for (i,r) in rows.enumerate(){
      if (kind==table and (i>0 or mode=="manuscript")) or (artwork and i>0){pagebreak(weak:true)}
      let title=if r.n!=none{block(width:100%,above:if kind==image and not artwork{lead}else{6pt},below:if kind==image and not artwork{lead}else{5pt},sticky:kind==table,[#if kind==table{strong([#r.supplement #r.n.])}else{[#r.supplement #r.n.]} #if r.title!=none{r.title}])}
      if kind==image{
        if artwork{align(center,r.body)}
        title
      }else{title;table-body(r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let declarations()={
    heading[Data Availability Statement]
    s(if named{"data-availability"}else{"data-availability-blind"});parbreak()
    heading[Competing Interests Statement]
    s(if named{"conflicts"}else{"conflicts-blind"});parbreak()
    if named{section("Acknowledgments","acknowledgements");section("Funding","funding");section("Author Contributions","author-contributions")}
    section("Disclaimer",if named{"disclaimer"}else{"disclaimer-blind"})
    section("AI disclosure",if named{"ai-use"}else{"ai-use-blind"})
    if present("notation"){heading[Notation];[The following symbols are used in this paper:];parbreak();s("notation")}
    section("Supplemental Materials","supplemental-materials")
  }
  let refs()=context{
    let entries=query(<endnote>).map(m=>m.value)
    if entries.len()>0 or ("list-of-cases","list-of-statutes","notes","additional-bibliography","bibliography","bib_manual").any(present){heading(numbering:none)[References]}
    let group(t,k)=if present(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    group("List of Cases","list-of-cases")
    group("List of Statutes","list-of-statutes")
    context{
      let entries=query(<endnote>).map(m=>m.value)
      if entries.len()>0 or present("notes"){heading(level:2,numbering:none)[Endnotes];for e in entries{block(width:100%,[#super(str(e.n)) #e.body])};s("notes")}
    }
    group("Bibliography","additional-bibliography")
    if present("bibliography") or present("bib_manual"){
      heading(level:2,numbering:none)[Works Cited]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.25in)}else{s("bib_manual")}
    }
  }
  let body()={abstract();s("body");s("figures");s("tables");appendix()}
  if mode in ("figures","tables"){capture(body(),source-only:true);deferred(if mode=="figures"{image}else{table},artwork:mode=="figures");section(if mode=="figures"{"Additional figure captions"}else{"Additional table notes"},if mode=="figures"{"figure-legends"}else{"table-legends"});return}
  if mode=="supplement"{heading[Supplementary material];s("supplement");s("supplementary");return}
  title();identity()
  if mode=="title"{abstract();declarations();return}
  if mode=="complete"{body()}else{capture(body())}
  declarations();refs()
  if mode=="complete"{section("Additional figure captions","figure-legends");section("Additional table notes","table-legends");section("Supplementary material","supplement");s("supplementary")}
  else{deferred(image);section("Additional figure captions","figure-legends");deferred(table);section("Additional table notes","table-legends");if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}}
}
