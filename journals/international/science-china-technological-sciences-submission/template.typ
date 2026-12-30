#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let named=not meta.is_blind
  let slots=if named{slots}else{
    let out=slots
    for k in ("competing-interests","data-availability","ethics-approval","consent"){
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
  let funding-at-end=g("funding_position",d:"title-note")=="acknowledgements"
  show: doc=>if mode in ("tables","figures"){doc}else{oni-figures(doc)}
  let lead=7.25pt
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()){e}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set table(inset:(x:4pt,y:3pt),stroke:(x:.5pt,y:none))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:10pt)
  show figure.caption:set text(size:10pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  let section(k,label,always:false,numbered:false)={
    if always or has(s(k)){if numbered{heading(label)}else{heading(numbering:none,label)};if has(s(k)){s(k);parbreak()}}
  }
  let title()={
    let funded=not funding-at-end and named and mode in ("main","complete","title-page") and has(s("funding"))
    if has(meta.title) or funded{
      block(width:100%,below:12pt,align(center,[#text(size:15pt,weight:"bold",meta.title)#if funded{footnote(numbering:n=>"†",[*Financial support:* #s("funding")])}]))
      if funded{counter(footnote).update(0)}
    }
  }
  let identity()=if named{
    let families=g("author_surnames").split(regex("[ \\t]*;[ \\t]*"))
    let display(i,a)={
      let family=families.at(i,default:"")
      if has(family){
        let name=a.name
        let chars=name.clusters()
        let count=family.clusters().len()
        if count<=chars.len() and lower(chars.slice(0,count).join(""))==lower(family) and (count==chars.len() or chars.at(count)==" "){upper(family)+chars.slice(count).join("")}
        else if count<=chars.len() and lower(chars.slice(chars.len() - count).join(""))==lower(family) and (count==chars.len() or chars.at(chars.len() - count - 1)==" "){chars.slice(0,chars.len() - count).join("")+upper(family)}
        else{name}
      }else{a.name}
    }
    let all-units=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.enumerate().map(((i,a))=>[
        #display(i,a)#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}
      ]).join(", ")))
      for (i,u) in all-units.enumerate(){align(center,[#super(str(i+1)) #u]);parbreak()}
      for (i,a) in authors.enumerate(){
        for (k,label) in (("email","E-mail"),("address","Address"),("present_address","Present address"),("note","Author note"),("orcid","ORCID")){
          if has(a.at(k,default:"")){[#display(i,a) — #label: #a.at(k)];parbreak()}
        }
      }
    }
    if has(s("author-note")){s("author-note");parbreak()}
    section("contact-details",[Contact details])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:1em)
  }
  if mode=="title-page"{title();identity();return}
  if mode=="cover-letter"{title();if named{identity();s("cover-letter")};return}
  let supplemental()={
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      if h.numbering!=none{
        counter(math.equation).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      }
      context block(width:100%,above:12pt,below:6pt,sticky:true,if h.numbering==none{h.body}else{[Appendix #numbering("A",counter(heading).at(h.location()).first(default:1)) #h.body]})
    }
    set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first(default:0)),n))
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    if has(s("appendix")){
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first(default:0)),n))
      s("appendix")
    }
    if has(s("supplementary")){
      set figure(numbering:"S1")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      section("supplementary",[Supplementary material])
    }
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
  title()
  if named{identity()}
  article-body()
  if has(s("figure-legends")){section("figure-legends",[Figure captions])}
  if has(s("appendix")){supplemental()}
  else if has(s("supplementary")){section("supplementary",[Supplementary material])}
  if named{
    section("author-contribution",[Author contributions])
    if funding-at-end and (has(s("funding")) or has(s("acknowledgements"))){
      heading(numbering:none)[Acknowledgements]
      if has(s("funding")){[ #s("funding") ];parbreak()}
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    }else{section("acknowledgements",[Acknowledgements])}
  }
  section("ethics-approval",[Ethical approval])
  section("consent",[Informed consent])
  section("competing-interests",[Conflict of interest],always:true)
  section("data-availability",[Data availability])
  refs()
  if mode=="complete" and named{section("cover-letter",[Cover letter])}
  else if named and has(s("cover-letter")){[The cover letter is supplied separately.]}
}
