#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:13.5pt,right:13.55pt))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:1in,bottom:1in,left:89.85pt,right:77.85pt),numbering:(..ns)=>text(size:10pt,"Page "+str(ns.pos().first())),number-align:center)
  set text(font:latin-serif,size:10.5pt,lang:"en",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:9.35pt,all:true),leading:10.5pt*1.725-10.5pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:7pt,spacing:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
  show heading.where(level:3):set text(font:latin-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show heading.where(level:3):set block(above:6pt,below:12pt,sticky:true)
  show quote:set text(style:"italic")
  show footnote.entry:set text(font:latin-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.2pt,spacing:0pt,first-line-indent:0pt,justify:false)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set text(font:latin-serif,size:10.5pt,weight:"bold",top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(leading:10.5pt*.15,first-line-indent:0pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,c))
  set table(stroke:.5pt,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:10.5pt*.15,spacing:0pt)
  show footnote.entry:f=>context{if not query(<misqe-artnote>).any(m=>m.value==f.note.location()){f}}
  show:if part=="figures"{it=>it}else{oni-figures}
  let title(t:meta.title)=block(width:100%,sticky:true,above:6pt,below:6pt,{set par(first-line-indent:0pt,leading:3pt,justify:false);text(font:latin-sans,size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt,t)})
  let sec(h,k,force:false)=if force or has(s(k)){heading(level:1,numbering:none,h);if has(s(k)){s(k)}}
  let sub(h,k)={
    heading(level:2,numbering:none,h)
    if has(s(k)){s(k)}
  }
  let briefing()={
    {show heading:set text(font:latin-sans,size:18pt,weight:"bold",top-edge:18pt,bottom-edge:0pt);show heading:set align(left);heading(level:1,numbering:none)[Executive Briefing: #meta.title]}
    sub([The Key Problem],"executive-key-problem")
    sub([Key Insights],"executive-key-insights")
    sub([What Executives Should Do],"executive-action")
  }
  let byline()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,below:0pt,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,above:0pt,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
    }
  }
  let appendix()=if has(s("appendix")){
    let c=s("appendix")
    let ns=c.at("children",default:(c,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    let section(doc,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      doc
    }
    if cuts.len()==0{heading[About the Research];section(c,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }else{heading(level:1,numbering:none)[Appendix: About the Research]}
  let q-and-a()={
    heading(level:1,numbering:none)[Question-and-Answer Section for Answer Engines]
    for i in range(1,4){
      let q=s("qa-question-"+str(i))
      let a=s("qa-answer-"+str(i))
      if has(q){block(width:100%,sticky:true,strong(q))}
      if has(a){a}
    }
  }
  let art-source(c)=if has(c){
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:d.body,title:d.title,note:d.note,translated:d.translated,footnotes:d.footnotes))<misqe-art>])
    }
    show figure.where(kind:table):none
    show table:none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    set heading(bookmarked:false,outlined:false)
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<misqe-artnote>])}
    pdf.artifact(c)
  }
  if part=="qa"{q-and-a();return}
  if part=="cover-letter"{title();if named{sec([Cover letter],"cover-letter")};return}
  if part=="figures"{
    art-source(s("body"));art-source(s("figures"));art-source(appendix())
    context{for (i,a) in query(<misqe-art>).map(x=>x.value).enumerate(){if i>0{pagebreak(weak:true)};if a.title!=none{block(width:100%,sticky:true,[#a.supplement #a.n: #a.title])};align(center,a.body);if a.translated!=none{block(a.translated)};if a.note!=none{block(a.note)};a.footnotes}}
    return
  }
  briefing()
  pagebreak(weak:true)
  title()
  if has(s("abstract")){
    set text(size:12pt,style:"italic",top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
    s("abstract")
  }
  byline()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  let body=s("body")
  if has(body){body}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  let body-heads=if has(body){body.at("children",default:(body,)).filter(e=>e.func()==heading).map(e=>lower(number-text(e.body)))}else{()}
  let rec=g("recommendations_heading",d:"Recommendations for Digital Leaders")
  sec(rec,"recommendations",force:not body-heads.any(h=>h.starts-with("recommendations for ")))
  sec([Concluding Comments],"concluding-comments",force:not body-heads.any(h=>h=="concluding comments"))
  if named{sec([Acknowledgments],"acknowledgements")}
  sec([AI disclosure],if named{"ai-disclosure"}else{"ai-disclosure-blind"})
  appendix()
  if named and part in ("complete","final"){sec([About the Authors],"author-biographies")}
  if has(s("bib_manual")){sec([References],"bib_manual")}
  if part=="final"{
    if range(1,4).any(i=>has(s("qa-question-"+str(i))) or has(s("qa-answer-"+str(i)))){block([The question-and-answer section is provided separately for the article webpage.])}
  }else{q-and-a()}
  if part=="complete" and named{sec([Cover letter],"cover-letter")}
}
