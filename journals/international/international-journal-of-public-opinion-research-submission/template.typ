#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named=not meta.is_blind and mode in ("title","complete","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let short(t)={
    let result=""
    for w in t.split(" "){
      if (result+" "+w).len()>50{break}
      result=if result==""{w}else{result+" "+w}
    }
    if result==""{t.split(" ").first()}else{result}
  }
  let running=if has(g("short_title")){g("short_title")}else{short(meta.title)}
  set page(paper:"a4",margin:1in,header:context{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    grid(columns:(1fr,auto),gutter:12pt,align(left,if mode=="title"{[Running head: #upper(running)]}else{upper(running)}),if mode!="title"{str(counter(page).get().first())})
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:none)
  show footnote.entry:e=>if mode!="manuscript"{e}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(en,zh,tw)=block(width:100%,above:5pt,below:5pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      for a in authors{
        block(width:100%,sticky:true,align(center,strong(a.name)))
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if units.len()>0{align(center,units.dedup().join("; "))}
        for (label,value) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Fax",a.at("fax",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){
          if has(value){align(center,[#label: #value])}
        }
        if a.at("corresponding",default:false){align(center,[Corresponding author])}
      }
      section("Contact details","contact-details")
      section("Author Note","author-note")
      section("Biographical statements","biography")
      section("Funding","funding")
      section("Acknowledgements","acknowledgements")
      section("Conflicts of interest","conflicts")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Author contributions","author-contributions")
      section("Data availability","data-availability")
      section("AI use and disclosure","ai-declaration")
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(body,caption)={
    let values=graphic-alt(body)
    let cap=number-text(caption)
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #supplied.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  let inline-figure(p)={
    let alt()=if p.kind==image{alt-line(p.body,p.title)}
    if p.above{p.captions;alt();v(5pt);p.body}else{p.body;v(5pt);p.captions;alt()}
    if p.note!=none{block(above:3pt,{set par(leading:3pt,spacing:3pt);text(size:10pt,p.note)})}
    p.footnotes
  }
  let main-body()={
    let body=s("body")
    let pieces=if has(body) and body.has("children"){body.children}else{(body,)}
    let first=pieces.find(v=>v!=none and v.func()==heading)
    show heading.where(level:1):h=>if first!=none and first.body in ([Introduction],[INTRODUCTION]) and h.body==first.body{[]}else{block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong(h.body)))}
    oni-run-in-headings(body,levels:(4,5))
  }
  let note-counter=counter("ijpor-footnote")
  let collect-note(f)=context{
    note-counter.step()
    context{
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<ijpor-note>#super(str(n))]
    }
  }
  let footnotes()=context{
    let items=query(<ijpor-note>).map(x=>x.value)
    if items.len()>0 or present("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for x in items{block([#super(str(x.n)) #x.body])}
      if present("notes"){s("notes")}
    }
  }
  let record(f,group:"main",only:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    let row=(group:group,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none))
    pdf.artifact([#metadata(row)<ijpor-display>])
    if not only{block(width:100%,above:10pt,below:10pt,align(center,[\[#f.supplement #n about here; export the separate original file.\]]))}
  }
  let bare(t,group:"main",only:false)=pdf.artifact([
    #metadata((group:group,kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<ijpor-display>
    #if not only{block(width:100%,above:10pt,below:10pt,align(center,[\[Table about here; export Separate original tables.\]]))}
  ])
  let capture(body,group:"main",only:false)={
    show figure.where(kind:image):set figure(alt:"Separate figure supplied with the submission.")
    show figure.where(kind:table):set figure(alt:"Separate table supplied with the submission.")
    show figure:f=>record(f,group:group,only:only)
    show table:t=>bare(t,group:group,only:only)
    if only{
      show text:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijpor-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      body
    }else{body}
  }
  let publication-appendix(only:false,inline:false)=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if not only{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}])))
        let content=pieces.slice(start,stop).join()
        if not only and cuts.len()==0{heading(level:1)[Appendix]}
        if inline{oni-run-in-headings(content,levels:(4,5))}else{capture(oni-run-in-headings(content,levels:(4,5)),group:"appendix",only:only)}
      }
    }
  }
  let caption(row,notes:true)={
    set par(first-line-indent:0pt)
    if row.n!=none{block(width:100%,sticky:true,strong([#row.supplement #row.n]))}
    if row.title!=none{block(width:100%,sticky:true,emph(row.title))}
    if row.kind==image{alt-line(row.body,row.title)}
    if row.translated!=none{block(row.translated)}
    if notes and row.note!=none{block(above:3pt,{set par(leading:3pt,spacing:3pt);text(size:10pt,row.note)})}
  }
  let captions()=context{
    let rows=query(<ijpor-display>).map(x=>x.value).filter(x=>x.n!=none or x.kind==image)
    for (key,head) in (("main",[List of Tables and Figures]),("appendix",[Publication Appendix – Table and Figure Captions])){
      let selected=rows.filter(x=>x.group==key)
      if selected.len()>0{pagebreak(weak:true);heading(numbering:none,head);for row in selected{caption(row)}}
    }
  }
  let originals(kind)=context{
    let rows=query(<ijpor-display>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,row) in rows.enumerate(){
      if i>0{pagebreak(weak:true)}
      caption(row,notes:false)
      row.body
      if row.note!=none{block(above:3pt,{set par(leading:3pt,spacing:3pt);text(size:10pt,row.note)})}
      if row.footnotes!=none{row.footnotes}
    }
  }
  let online()=if present("supplement"){
    title(t:[Supplementary material – online only])
    set figure(numbering:n=>[S#n])
    set math.equation(numbering:n=>[(S#n)])
    show:oni-figures.with(layout:inline-figure)
    oni-run-in-headings(s("supplement"),levels:(4,5))
  }
  if mode=="title"{title-page()}
  else if mode=="online-only"{online();if present("supplement"){refs()}}
  else if mode in ("figures","tables"){
    show footnote.entry:e=>context{if not query(<ijpor-source-note>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures")},only:true)
    publication-appendix(only:true)
    title(t:if mode=="figures"{[Separate original figures]}else{[Separate original tables]})
    originals(if mode=="figures"{image}else{table})
  }
  else if mode=="publication-appendix"{
    publication-appendix()
  }
  else if mode=="complete"{
    if named{title-page();if present("abstract") or present("body"){pagebreak(weak:true)}}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    title()
    show:oni-figures.with(layout:inline-figure)
    main-body();s("tables");s("figures")
    publication-appendix(inline:true)
    online()
    refs()
  }
  else{
    if present("abstract") or meta.keywords_list.len()>0{
      if present("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")}}
      if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
      if present("body"){pagebreak(weak:true)}
    }
    title()
    if named and mode!="complete"{for a in authors{block(a.name);let u=a.affiliation_list.map(v=>v.at("name",default:"")).filter(has);if u.len()>0{block(u.join("; "))}}}
    {
      set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
      show footnote:collect-note
      capture({main-body();s("tables");s("figures")})
    }
    section("Data availability","data-availability-blind")
    section("AI use and disclosure","ai-declaration-blind")
    refs()
    footnotes()
    publication-appendix(only:true)
    captions()
    if present("appendix"){notice("Publication appendix is submitted separately. Select Appendix – for publication to export it.","出版附录需另交，请选择出版附录导出。","出版附錄須另交，請選擇出版附錄匯出。")}
    if present("supplement"){notice("Online supplementary material is submitted separately. Select Supplementary file – online only to export it.","在线补充材料需另交，请选择仅在线补充材料导出。","線上補充資料須另交，請選擇僅線上補充資料匯出。")}
  }
}
