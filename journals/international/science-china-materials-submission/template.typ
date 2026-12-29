#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let slots=if named{slots}else{
    let out=slots
    for k in ("competing-interests","data-availability","ethics-approval"){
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
  show: doc=>if mode in ("supplement","graphical"){oni-figures(doc)}else{doc}
  let lead=15.6pt
  let kind=g("article_type",d:"article")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()){e}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:1):it=>block(width:100%,above:14pt,below:7pt,sticky:true,upper(it.body))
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
  let title()=if has(meta.title){block(width:100%,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let identity()=if named{
    for a in authors{
      strong([#a.name#if a.at("corresponding",default:false){super("*")}])
      parbreak()
      if units(a).len()>0{units(a).join("; ");parbreak()}
      for (k,label) in (("email","E-mail"),("orcid","ORCID"),("address","Address"),("present_address","Present address"),("note","Author note")){
        if has(a.at(k,default:"")){[#label: #a.at(k)];parbreak()}
      }
    }
    section("author-note",[Author note])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1em)
  }
  if mode=="title-page"{title();identity();return}
  if mode=="cover-letter"{title();if named{identity();s("cover-letter")};return}
  let graphical()={
    show image:set image(width:5cm,height:5cm,fit:"contain")
    set figure(numbering:none,supplement:none)
    if has(s("graphical-abstract")){s("graphical-abstract")}
  }
  if mode=="graphical"{title();graphical();return}
  let supplemental()={
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      if h.numbering!=none{counter(math.equation).update(0)}
      context block(width:100%,above:14pt,below:7pt,sticky:true,if h.numbering==none{h.body}else{[Appendix #numbering("A",counter(heading).at(h.location()).first(default:1)) #h.body]})
    }
    set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first(default:0)),n))
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    if has(s("appendix")){s("appendix")}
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
      if not source-only{context block(width:100%,above:5pt,below:5pt,[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} appears at the end of the manuscript.])}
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
      else if kind==table{cap;{set footnote(numbering:"a");x.body}}
      else{if has(x.num){block(width:100%,sticky:true,[Figure #x.num])};align(center,x.body)}
      if kind==table or legends{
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
    {
      if kind in ("letter","perspective","concept","highlight"){
        show heading:it=>[#it.body. #h(.25em)]
        oni-run-in-headings(slots.at("body",default:[]),levels:(1,2,3,4,5,6))
      }else{slots.at("body",default:[])}
    }
    section("ethics-approval",[Compliance and ethics])
    s("tables")
    s("figures")
  }
  if mode in ("tables","figures"){
    title()
    replay(if mode=="tables"{table}else{image})
    collect(article-body(),source-only:true)
    return
  }
  title()
  if named{identity()}
  collect(article-body())
  refs()
  if named{
    if has(s("acknowledgements")) or has(s("funding")){
      heading(numbering:none)[Acknowledgements]
      s("acknowledgements")
      if has(s("funding")){parbreak();s("funding")}
    }
    section("author-contribution",[Author contributions],always:true)
  }
  section("competing-interests",[Conflict of interest],always:true)
  section("data-availability",[Data availability])
  if has(s("supplementary-information")) or has(s("appendix")) or has(s("supplementary")){
    section("supplementary-information",[Supplementary Information],always:true)
    if has(s("appendix")) or has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
  }
  replay(image,legends:true)
  replay(table)
  replay(image)
  if has(s("abstract-zh")) or has(g("title_zh")) or (named and has(g("author_names_zh"))){
    heading(numbering:none)[中文摘要]
    if has(g("title_zh")){strong(g("title_zh"));parbreak()}
    if named and has(g("author_names_zh")){g("author_names_zh");parbreak()}
    s("abstract-zh")
  }
  if named{
    section("author-biographies",[Author biographies])
    {set figure(numbering:none,supplement:none);section("author-photos",[Author photos])}
  }
  if mode=="complete"{supplemental();if named{section("cover-letter",[Cover letter])}}
  else if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
  if has(s("graphical-abstract")){
    pagebreak(weak:true)
    heading(numbering:none)[Graphical abstract]
    graphical()
  }
}
