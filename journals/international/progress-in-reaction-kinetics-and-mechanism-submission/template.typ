#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let slots=if named{slots}else{
    let out=slots
    for k in ("competing-interests","ai-declaration","data-availability","ethics-approval"){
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
  show: doc=>if mode in ("revision","tables","figures"){doc}else{oni-figures(doc)}
  let word=g("form",d:"word")=="word"
  let lead=if word{7pt}else{2.5pt}
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()){e}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:if word{(x:90pt,y:72pt)}else{(x:72pt,y:72pt)},numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(first-line-indent:(amount:if word{10.1pt}else{15pt},all:false),justify:false,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set table(inset:(x:4pt,y:3pt),stroke:(x:.5pt,y:none))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:10pt)
  show figure.caption:set text(size:12pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  let section(k,label,always:false,numbered:false)={
    if always or has(s(k)){if numbered{heading(label)}else{heading(numbering:none,label)};if has(s(k)){s(k);parbreak()}}
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,align(center,text(size:18pt,weight:"bold",meta.title)))}
  let identity()=if named{
    for a in authors{
      strong(a.name)
      parbreak()
      if units(a).len()>0{units(a).join("; ");parbreak()}
      for (k,label) in (("email","E-mail"),("orcid","ORCID"),("address","Address"),("present_address","Present address"),("note","Author note")){
        if has(a.at(k,default:"")){[#label: #a.at(k)];parbreak()}
      }
    }
    section("author-note",[Author note])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1em)
  }
  if mode=="title-page"{title();identity();return}
  if mode=="cover-letter"{title();if named{identity();s("cover-letter");section("highlights",[Highlights])};return}
  if mode=="rebuttal-letter"{title();if named and has(s("rebuttal-letter")){s("rebuttal-letter")};return}
  let supplemental()={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
    if has(s("supplementary")){section("supplementary",[Supplementary material])}
  }
  if mode=="supplement"{title();supplemental();return}
  let art-item(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p!=none{p.title}else if f.caption!=none{f.caption.body},translated:if p!=none{p.translated},note:if p!=none{p.note},footnotes:none)
    pdf.artifact([#metadata(item)<ind-artwork>])
  }
  let collect(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>{
      art-item(f)
      if not source-only{context block(width:100%,above:5pt,below:5pt,[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} is supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<ind-artwork>#if not source-only{block(width:100%,[The table is supplied separately.])}])
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let replay(kind,legends:false)=context{
    let items=query(<ind-artwork>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0 or (legends and has(s("figure-legends"))){heading(numbering:none,if kind==table{[Tables]}else if legends{[Figure captions]}else{[Figures]})}
    for x in items{
      let cap=if has(x.num) or has(x.title){block(width:100%,sticky:kind==table,above:6pt,below:5pt)[#if has(x.supplement){x.supplement;[ ]}#if has(x.num){x.num;[. ]}#x.title]}
      if legends{cap}
      else if kind==table{cap;x.body}
      else{align(center,x.body);cap}
      {
        if has(x.translated){x.translated}
        if has(x.note){x.note}
        if has(x.footnotes){x.footnotes}
      }
      parbreak()
    }
    if legends and has(s("figure-legends")){s("figure-legends")}
  }
  let article-body()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    slots.at("body",default:[])
    s("tables")
    s("figures")
  }
  if mode in ("tables","figures"){
    title()
    replay(if mode=="tables"{table}else{image})
    collect(article-body(),source-only:true)
    if mode=="figures" and has(s("figure-legends")){s("figure-legends")}
    return
  }
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","revision"){"1"}else{none},number-clearance:8pt,numbering-scope:"document")
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  title()
  if named{identity()}
  if mode=="revision"{collect(article-body())}else{article-body()}
  if has(s("figure-legends")){if mode=="revision"{[Figure captions are supplied with the figures.];parbreak()}else{section("figure-legends",[Figure captions])}}
  if named{
    section("author-contribution",[Author contributions],always:true,numbered:true)
    if has(s("acknowledgements")) or has(s("funding")){
      heading([Acknowledgments])
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding");parbreak()}
    }
  }
  section("ethics-approval",[Ethical statement],numbered:true)
  section("competing-interests",[Conflict of interest],always:true,numbered:true)
  section("data-availability",[Data availability],always:true,numbered:true)
  section("ai-declaration",[AI use disclosure],always:true,numbered:true)
  if has(s("supplementary-information")) or has(s("supplementary")) or has(s("appendix")){
    heading([Supplementary Information])
    if has(s("supplementary-information")){s("supplementary-information");parbreak()}
    if has(s("supplementary")) or has(s("appendix")){[Supplementary materials are provided as a separate file.];parbreak()}
  }
  refs()
  if mode!="complete" and named and (has(s("cover-letter")) or has(s("highlights"))){[The cover letter and its highlights are supplied separately.];parbreak()}
  if mode=="revision" and named and has(s("rebuttal-letter")){[The rebuttal letter is supplied separately.];parbreak()}
  if mode in ("main","complete"){supplemental()}
  if mode=="complete" and named{
    section("cover-letter",[Cover letter])
    section("highlights",[Highlights])
    section("rebuttal-letter",[Rebuttal letter])
  }
}
