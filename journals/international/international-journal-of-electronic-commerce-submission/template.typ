#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let slots=if named{slots}else{
    let out=slots
    for k in ("competing-interests","data-availability","funding"){
      if k in out{let _=out.remove(k)}
      if k+"-blind" in out{out.insert(k,out.at(k+"-blind"))}
    }
    out
  }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  show:doc=>if mode in ("supplement","instrument","rebuttal-letter","author-letter"){oni-figures(doc)}else{doc}
  let lead=15.6pt
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context if not query(<hidden-note>).any(m=>m.value==e.note.location()){e}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set table(inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:11pt)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  let section(k,label,always:false)={
    if always or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    for a in authors{
      strong([#a.name#if a.at("corresponding",default:false){super("*")}])
      parbreak()
      if units(a).len()>0{units(a).join("; ");parbreak()}
      for (k,label) in (("email","E-mail"),("orcid","ORCID"),("address","Address"),("present_address","Present address"),("note","Author note")){
        if has(a.at(k,default:"")){[#label: #a.at(k)];parbreak()}
      }
    }
    for (k,label) in (("author-note",[Author note]),("contact-details",[Contact details]),("biography",[Biographical notes]),("author-biographies",[Author biographies])){section(k,label)}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1em)
  }
  if mode=="author-letter"{
    title()
    if named{identity();section("funding",[Funding]);section("acknowledgements",[Acknowledgements]);section("cover-letter",[Cover letter]);section("reviewer-suggestions",[Suggested reviewers])}
    return
  }
  if mode=="rebuttal-letter"{title();section("rebuttal-letter",[Response to reviewers]);return}
  if mode=="instrument"{title();section("research-instrument",[Research instruments]);return}
  if mode=="supplement"{title();section("supplementary",[Supplementary material]);return}
  let art-item(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p!=none{p.title}else if f.caption!=none{f.caption.body},translated:if p!=none{p.translated},note:if p!=none{p.note},footnotes:none)
    pdf.artifact([#metadata(item)<ind-artwork>])
  }
  let collect(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>{
      art-item(f)
      if not source-only{context block(width:100%,above:5pt,below:5pt,[Insert #f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} here])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<ind-artwork>#if not source-only{block(width:100%,[The table appears at the end of the manuscript.])}])
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let replay(kind,first-break:true)=context{
    let items=query(<ind-artwork>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0{
      for (i,x) in items.enumerate(){
        if first-break or i>0{pagebreak(weak:true)}
      let cap=if has(x.num) or has(x.title){block(width:100%,sticky:kind==table,above:6pt,below:5pt)[#if has(x.supplement){x.supplement;[ ]}#if has(x.num){x.num;[. ]}#x.title]}
      if kind==table{cap;x.body}
      else{align(center,x.body);cap}
      {
        if has(x.translated){x.translated}
        if has(x.note){x.note}
        if has(x.footnotes){x.footnotes}
      }
      parbreak()
    }
    }
  }
  let body-content()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    slots.at("body",default:[])
    s("tables")
    s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        if h.numbering!=none{
          counter(math.equation).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
        }
        context block(width:100%,above:12pt,below:8pt,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first(default:1)) #h.body])
      }
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first(default:0)),n))
      set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first(default:0)),n))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      s("appendix")
    }
  }
  if mode in ("tables","figures"){
    title()
    replay(if mode=="tables"{table}else{image},first-break:false)
    collect(body-content(),source-only:true)
    if mode=="figures" and has(s("figure-legends")){s("figure-legends")}
    return
  }
  title()
  if named{identity()}
  collect(body-content())
  if named{section("acknowledgements",[Acknowledgements])}
  section("funding",[Funding])
  section("competing-interests",[Conflict of interest])
  section("data-availability",[Data availability])
  if mode!="complete"{
    if has(s("research-instrument")){[Research instruments are supplied separately.];parbreak()}
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if has(s("rebuttal-letter")){[The response to reviewers is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The author details letter is supplied separately.];parbreak()}
  }
  refs()
  replay(table)
  replay(image)
  if has(s("figure-legends")){section("figure-legends",[Figure captions])}
  if mode=="complete"{
    section("research-instrument",[Research instruments])
    section("supplementary",[Supplementary material])
    section("rebuttal-letter",[Response to reviewers])
    if named{section("cover-letter",[Cover letter]);section("reviewer-suggestions",[Suggested reviewers])}
  }
}
