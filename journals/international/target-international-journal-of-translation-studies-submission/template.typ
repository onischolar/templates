#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:4cm,y:3.85cm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set block(above:27.6pt,below:27.6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set list(indent:0pt)
  set enum(indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  let source(note)=if has(note){note;parbreak()}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;table-body(p.body);source(p.note);p.footnotes}
    else{p.body;p.captions;source(p.note);p.footnotes}
  })
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(justify:false,first-line-indent:0pt);strong(meta.title)})}
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if units.len()>0{[; #units.join("; ")]}])
      for (label,v) in (("Email",a.at("email",default:"")),("Address",a.at("address",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("correspondence_address")){block([*Correspondence:* #g("correspondence_address")])}
    s("correspondence")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:0pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:14pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let capture(content)={
    show figure.where(kind:image):set figure(alt:"Figure at end of manuscript")
    show figure.where(kind:table):set figure(alt:"Table at end of manuscript")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      block(width:100%,align(center,[INSERT #if f.kind==table{"TABLE"}else{"FIG"} #n HERE]))
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:tab,title:none,note:none,translated:none,footnotes:none))<export-art>])
      block([INSERT TABLE HERE])
    }
    content
  }
  let replay()=context{
    let items=query(<export-art>).map(m=>m.value)
    items=items.filter(x=>x.kind==table)+items.filter(x=>x.kind!=table)
    for (i,x) in items.enumerate(){
      pagebreak(weak:true)
      set footnote.entry(separator:none)
      let cap=if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if x.kind==table{cap;table-body(x.body)}else{align(center,x.body);cap}
      source(x.note);x.translated;x.footnotes
    }
  }
  let first-page()={
    title()
    identity()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    sec("author-biography",[Author biographies],allow:named)
  }
  if mode=="title-page"{first-page();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  first-page()
  capture({s("body");s("tables");s("figures")})
  if named{sec("ai-disclosure",[Use of artificial intelligence])}else{sec("ai-disclosure-blind",[Use of artificial intelligence])}
  sec("funding",[Funding information],allow:named)
  sec("acknowledgements",[Acknowledgments],allow:named)
  refs();capture(appendix());replay()
  if mode=="complete"{sec("supplement",[Supplementary material])}else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
