#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let journal=g("journal",d:"plms")
  let journal-name=(plms:"Proceedings of the London Mathematical Society",jlms:"Journal of the London Mathematical Society",jtop:"Journal of Topology",blms:"Bulletin of the London Mathematical Society",tlms:"Transactions of the London Mathematical Society").at(journal)
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:32mm,y:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("STIX Two Text",)+latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:1em,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  set footnote.entry(separator:none) if mode=="manuscript"
  show footnote:f=>if mode=="manuscript"{context{pdf.artifact([#metadata(f.location())<lms-inline-note>]);[ (#f.body)]}}else{f}
  show footnote.entry:f=>context{if not query(<lms-inline-note>).any(m=>m.value==f.note.location()){f}}
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    block(above:0pt,below:14pt,strong(text(size:18pt,meta.title)))
  }
  if mode in ("cover-letter","editor-notes"){
    title-block()
    block([Journal: #journal-name])
    if named{
      block(authors.map(a=>a.name).join(", "))
      if mode=="cover-letter"{head([Cover letter],s("cover-letter"))}else{head([Notes for Editor],s("editor-notes"))}
    }
    return
  }
  title-block()
  if named{
    set par(first-line-indent:0pt,justify:false)
    block(above:4pt,text(weight:"bold",size:12pt,authors.map(a=>a.name).join(", ")))
    for a in authors{
      block(above:4pt,[#a.name
        #if has(units(a)){[, #units(a).join("; ")]}
        #if a.at("corresponding",default:false){[ (corresponding author)]}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){linebreak();v}}
      ])
    }
    s("author-note")
  }
  {
    head([Abstract],s("abstract"))
    if has(g("msc_primary")) or has(g("msc_secondary")){
      block([*Mathematics Subject Classification 2020:* #g("msc_primary") #g("msc_secondary")])
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    let nodes=slots.body.at("children",default:(slots.body,))
    let isheading(n)=n.func()==heading and n.depth==1
    let title(n)=if isheading(n){lower(number-text(n.body))}else{""}
    let method=nodes.position(n=>title(n) in ("methodology","methods"))
    let intro=nodes.position(n=>title(n) in ("introduction","1 introduction","1. introduction"))
    let pos=if intro==none{let first=nodes.position(isheading);if first==none{nodes.len()}else{first}}else{let next=nodes.slice(intro+1).position(isheading);if next==none{nodes.len()}else{intro+1+next}}
    let insert=method==none and (has(s("methodology")) or not g("methodology_in_introduction",d:false))
    for (i,n) in nodes.enumerate(){
      if insert and i==pos{
        heading[Methodology]
        if has(s("methodology")){s("methodology")}
      }
      n
      if method!=none and i==method and has(s("methodology")){s("methodology")}
    }
    if insert and pos==nodes.len(){
      heading[Methodology]
      if has(s("methodology")){s("methodology")}
    }
    s("tables");s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first()),n))
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(sticky:true,above:10pt,below:6pt,strong([Appendix #numbering("A",n.first()). #h.body]))
      }
      s("appendix")
    }
    if named{
      head([Funding],s("funding"))
      head([Acknowledgements],s("acknowledgements"))
      head([Author contributions],s("author-contributions"))
    }
    head([Data availability statement],safe("data-availability"))
    head([Conflict of interest],safe("competing-interests"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:2pt)}else{s("bib_manual")}
    }
    head([Supplementary material],s("supplementary"))
  }
  if named and (has(s("cover-letter")) or has(s("editor-notes"))){
    if mode=="complete"{
      if has(s("cover-letter")){pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
      if has(s("editor-notes")){pagebreak(weak:true);head([Notes for Editor],s("editor-notes"))}
    }else{
      if has(s("cover-letter")){block([The cover letter is supplied separately.])}
      if has(s("editor-notes")){block([Editor-only notes are supplied separately.])}
    }
  }
}
