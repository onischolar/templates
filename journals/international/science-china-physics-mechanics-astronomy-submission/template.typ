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
  show: doc=>if mode in ("tables","figures"){doc}else{oni-figures(doc)}
  let lead=1.5pt
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set footnote.entry(separator:none) if mode in ("tables","figures")
  show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-notes(body,id,note:none)={
    counter("local-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("local-table-note").step()
          context{
            let mark=numbering("a",counter("local-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<table-note>).filter(m=>m.value.id==id){block(width:100%,above:3pt,text(size:9pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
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
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-notes(p.body,f.location(),note:p.note)
    let whole=block(breakable:true,{set par(first-line-indent:0pt);oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  let section(k,label,always:false,numbered:false)={
    if always or has(s(k)){if numbered{heading(label)}else{heading(numbering:none,label)};if has(s(k)){s(k);parbreak()}}
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,align(center,text(size:15pt,weight:"bold",meta.title)))}
  let identity()=if named{
    let native=g("native_names").split(regex("[ \\t]*;[ \\t]*"))
    let display(i,a)={
      let n=native.at(i,default:"")
      if has(n){a.name+" ("+n+")"}else{a.name}
    }
    let all-units=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.enumerate().map(((i,a))=>[
        #display(i,a)#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}
      ]).join(", ")))
      for (i,u) in all-units.enumerate(){align(center,[#super(str(i+1)) #u]);parbreak()}
      for (i,a) in authors.enumerate(){
        for (k,label) in (("email","E-mail"),("address","Address"),("present_address","Present address"),("note","Author note"),("orcid","ORCID")){
          if has(a.at(k,default:"")){[#a.name — #label: #a.at(k)];parbreak()}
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
  let supplemental(appendices:true, supplement:true)={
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
    if appendices and has(s("appendix")){
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first(default:0)),n))
      s("appendix")
    }
    if supplement and has(s("supplementary")){
      set figure(numbering:"S1")
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      section("supplementary",[Supplementary material])
    }
  }
  if mode=="supplement"{title();supplemental(appendices:false);return}
  let art-item(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(id:f.location(),kind:f.kind,num:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p!=none{p.title}else if f.caption!=none{f.caption.body},translated:if p!=none{p.translated},note:if p!=none{p.note},footnotes:none)
    pdf.artifact([#metadata(item)<ind-artwork>])
  }
  let collect(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>{
      art-item(f)
      if not source-only{context block(width:100%,above:5pt,below:5pt,[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} is supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((id:none,kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<ind-artwork>#if not source-only{block(width:100%,[The table is supplied separately.])}])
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
      else if kind==table{cap;if x.id==none{x.body}else{table-notes(x.body,x.id,note:x.note)}}
      else{align(center,x.body);cap}
      {
        if has(x.translated){x.translated}
        if has(x.note) and (x.kind!=table or x.id==none){x.note}
        if has(x.footnotes){x.footnotes}
      }
      parbreak()
    }
    if legends and has(s("figure-legends")){s("figure-legends")}
  }
  let article-body()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    block(width:100%,below:8pt,[*PACS:* #g("pacs")])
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
  if named{
    section("author-contribution",[Author contributions])
    if has(s("acknowledgements")) or has(s("funding")){
      heading(numbering:none)[Acknowledgements]
      s("acknowledgements")
      if has(s("funding")){parbreak();s("funding")}
    }
  }
  section("ethics-approval",[Ethical approval])
  section("consent",[Informed consent])
  section("competing-interests",[Conflict of interest],always:true)
  section("data-availability",[Data availability])
  refs()
  if has(s("appendix")){supplemental(supplement:false)}
  if mode=="complete"{
    if has(s("supplementary")){supplemental(appendices:false)}
    if named{section("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The cover letter is supplied separately.]}
  }
}
