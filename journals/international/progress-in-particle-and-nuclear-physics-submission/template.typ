#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let letter=g("paper_style",d:"a4-single")=="letter-review"
  let leading=if letter{8pt}else{2pt}
  let gap=if letter{18pt}else{12pt}
  let art-size=if letter{10pt}else{8pt}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:if letter{"us-letter"}else{"a4"},margin:if letter{(left:15.4mm,right:15.4mm,top:10mm,bottom:22mm)}else{(left:15.4mm,right:9.6mm,top:20mm,bottom:26mm)},footer:context {
    set text(size:10pt)
    set par(leading:2pt,first-line-indent:0pt)
    align(center,counter(page).display())
  },footer-descent:30%)
  set text(font:("New Computer Modern",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:gap,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(size:14.3pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  show figure:set block(above:gap,below:gap)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:art-size)
  show figure.caption:set par(first-line-indent:0pt,leading:if letter{8pt}else{1.5pt},spacing:gap,justify:true)
  show figure.caption:set align(left)
  set table(stroke:(_,y)=>(top:if y==0{.7pt}else{none},bottom:if y==0{.45pt}else{none}),inset:(x:4pt,y:3pt))
  show table:set text(size:art-size)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let safe(k,label)=section(if named{k}else{k+"-blind"},label)
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:art-size,leading:if letter{8pt}else{1.5pt},entry-spacing:if letter{8pt}else{1.5pt},hanging-indent:26pt)}
    else{s("bib_manual")}
  }
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:16pt,align(center,text(size:14.3pt,meta.title)))}
    if authors.len()>0{
      let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let orgs=authors.map(aff).flatten().dedup()
      let mark(a)=aff(a).map(v=>numbering("a",orgs.position(u=>u==v)+1)).join(",")
      block(width:100%,above:10pt,below:10pt,align(center,authors.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ])))
      block(width:100%,above:4pt,below:16pt,align(center,{
        set text(size:8pt,style:"italic")
        set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];linebreak()}
      }))
      for a in authors{
        let details=("department","address","location","email","phone","fax","orcid").map(k=>a.at(k,default:"")).filter(has)
        if details.len()>0 or a.at("corresponding",default:false){
          block(width:100%,above:2pt,below:2pt,{
            set text(size:8pt)
            set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
            [#if a.at("corresponding",default:false){[\* Corresponding author: ]}#a.name#if details.len()>0{[: #details.join("; ")]}]
          })
        }
      }
      section("contact-details","Contact details")
      section("present-address","Present address")
      section("group-authorship","Group authorship")
    }
  }
  let app()=if has(s("appendix")){
    counter(heading).update(0)
    let doc=s("appendix")
    let n=0
    let run=()
    let emit(items,n)=if items.len()>0{
      let a=numbering("A",calc.max(1,n))
      set math.equation(numbering:i=>[(#a.#i)])
      set figure(numbering:i=>[#a.#i])
      items.join()
    }
    set heading(numbering:(..v)=>if v.pos().len()==1{[Appendix #numbering("A",v.pos().first()).]}else{numbering("A.1.",..v.pos())},supplement:[Appendix])
    for x in doc.fields().at("children",default:(doc,)){
      if x.func()==heading and x.at("depth",default:1)==1{
        emit(run,n)
        run=()
        n+=1
        counter(math.equation).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        x
      }else{run.push(x)}
    }
    if n==0{
      heading(level:1)[Appendix]
      counter(math.equation).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    emit(run,n)
  }
  title()
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");refs();return}
  if has(s("abstract")){
    block(width:100%,above:18pt,below:8pt,sticky:true,[*Abstract*])
    {set par(first-line-indent:0pt);s("abstract")}
  }
  if meta.keywords_list.len()>0{block(width:100%,above:8pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  if g("contents",d:true){outline(title:[Contents],depth:3,indent:auto)}
  s("body")
  s("figures")
  s("tables")
  if named{
    section("author-contributions","CRediT authorship contribution statement")
    section("funding","Funding")
  }
  safe("conflicts","Declaration of competing interest")
  safe("data-availability","Data availability")
  safe("ai-use","Declaration of generative AI and AI-assisted technologies in the writing process")
  app()
  if named{section("acknowledgements","Acknowledgements")}
  refs()
  section("supplement-description","Supplementary material")
  if has(s("supplement")){
    if mode=="complete"{section("supplement","Supplementary material")}
    else{block(text(style:"italic")[Supplementary material is supplied separately.])}
  }
}
