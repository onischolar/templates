#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  set footnote(numbering:"1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top,inset:(x:4pt,y:5pt),stroke:(x,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show:oni-figures
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,text(size:14pt,weight:"bold",t)))}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.3in)}else{s("bib_manual")}
  }
  let selected(k)=if named and present(k){k}else{k+"-blind"}
  let ai=s(selected("ai-declaration"))
  let plain(t)={if t.func()==text{t.text}else if t.has("children"){t.children.map(x=>plain(x)).join()}else if t.has("body"){plain(t.body)}else{""}}
  let body=s("body")
  let nodes=if body==none{()}else if body.has("children"){body.children}else{(body,)}
  let methods=("method","methods","methodology","materials and methods","methods and materials","experimental","research methods","research methodology","empirical methods","empirical strategy")
  let method-start=nodes.position(n=>n.func()==heading and n.depth==1 and lower(plain(n.body)) in methods)
  let ai-ack=named and has(ai) and (g("ai_placement",d:"methods")=="ack" or method-start==none)
  let identity()=if named{
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if aff(a).len()>0{super(aff(a).map(v=>numbering("a",units.position(x=>x==v)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in people{
      let vals=("address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if vals.len()>0 or a.at("corresponding",default:false){block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}: #vals.join("; ")])}
    }
    if has(g("correspondence_title")){block([*Corresponding author title:* #g("correspondence_title")])}
    if has(g("correspondence_address")){block([*Correspondence address:* #g("correspondence_address")])}
    section("Contact details","contact-details")
  }
  let body-flow()={
    if has(ai) and not ai-ack{
      if method-start==none{body;heading(numbering:none)[Methods: AI disclosure];ai}
      else{
        let following=range(method-start+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
        let end=if following==none{nodes.len()}else{following}
        (nodes.slice(0,end)+(parbreak(),ai,parbreak())+nodes.slice(end)).join()
      }
    }else{body}
  }
  let declarations()={
    if named and (present("acknowledgements") or present("editorial-assistance") or ai-ack){
      heading(numbering:none)[Acknowledgements];s("acknowledgements");if present("editorial-assistance"){parbreak();s("editorial-assistance")};if ai-ack{parbreak();ai}
    }
    heading(numbering:none)[Funding]
    if present(selected("funding")){s(selected("funding"))}
    else if g("funding_status",d:"unspecified")=="none"{[The authors received no financial support for the research, authorship, and/or publication of this article.]}
    section("Declaration of Conflicting Interests",selected("conflicts"))
    section("Author contributions",selected("author-contributions"))
    section("Ethics",selected("ethics"))
    section("Data Availability Statement",selected("data-availability"))
    if named{
      let notes=people.filter(a=>has(a.at("present_address",default:"")) or has(a.at("note",default:"")))
      if notes.len()>0 or present("author-note"){
        heading(numbering:none)[Author notes]
        for a in notes{block([#a.name:#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}#if has(a.at("note",default:"")){[ #a.note]}])}
        s("author-note")
      }
    }
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      for c in (figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let artwork-capture(doc)={
    show figure.where(kind:image):f=>context{
      let parts=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if parts==none{f.body}else{parts.body},title:if parts==none{if f.caption==none{none}else{f.caption.body}}else{parts.title},translated:if parts==none{none}else{parts.translated},note:if parts==none{none}else{parts.note},footnotes:if parts==none{none}else{parts.footnotes}))<energy-art>])
    }
    set table(stroke:none,inset:0pt)
    show table:t=>pdf.artifact([])
    show figure.where(kind:table):f=>pdf.artifact([])
    show selector(text).or(heading,raw,quote,ref,math.equation,list,enum,parbreak,pagebreak,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<energy-hidden-note>])}
    pdf.artifact(doc)
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<energy-hidden-note>).any(m=>m.value==e.note.location()){e}
    artwork-capture({s("body");s("figures");s("tables");appendix()})
    context for (i,r) in query(<energy-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,r.body);block([Figure #r.n. #r.title])
      if has(r.translated){r.translated};if has(r.note){r.note};if has(r.footnotes){r.footnotes}
    }
    return
  }
  if mode=="appendix"{title(t:[Appendices]);appendix();refs();return}
  if mode=="supplement"{title(t:[Supporting Information]);title();s("supplement");refs();return}
  if mode=="cover"{title(t:[Cover letter]);title();if named{identity();s("cover-letter");if present("editorial-assistance"){parbreak();s("editorial-assistance")}};return}
  title();identity()
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  body-flow();s("figures");s("tables")
  if present("appendix"){
    if mode=="complete" or g("appendix_placement",d:"inline")=="inline"{appendix()}
    else{block(width:100%,emph(if meta.lang_code=="zh"{[附录另交。]}else{[The appendices are supplied separately.]}))}
  }
  declarations();refs()
  if present("supplement"){
    if mode=="complete"{section("Supporting Information","supplement")}
    else{block(width:100%,above:lead,below:lead,emph(if meta.lang_code=="zh"{[补充材料另交。]}else{[Supporting information is supplied separately.]}))}
  }
  if named and (present("cover-letter") or present("editorial-assistance")){
    if mode=="complete"{section("Cover letter","cover-letter");if present("editorial-assistance"){s("editorial-assistance")}}
    else{block(width:100%,emph(if meta.lang_code=="zh"{[投稿信另交。]}else{[The cover letter is supplied separately.]}))}
  }
}
