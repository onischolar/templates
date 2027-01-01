#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:(x:none,y:.5pt),inset:5pt)
  show footnote.entry:f=>context{if not query(<jal-hidden-note>).any(m=>m.value==f.note.location()){f}}
  show: if part=="figures"{it=>it}else{oni-figures}
  let sec(h,k)=if has(s(k)){heading(level:1,numbering:none,h);s(k)}
  let visible(h,k)=sec(h,if named{k}else{k+"-blind"})
  let title()=block(width:100%,sticky:true,below:12pt,align(center,text(size:16pt,weight:"bold",meta.title)))
  let byline()=if named{
    let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
    let all=authors.map(units).flatten().dedup(key:u=>u.name)
    let marks(a)=units(a).map(u=>numbering("a",all.position(x=>x.name==u.name)+1)).join(",")
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(width:100%,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if corr!=none and a==corr{super("*")}#if has(a.at("present_address",default:"")){footnote(a.present_address)}]).join(", "))
    for (i,u) in all.enumerate(){block([#super(numbering("a",i+1)) #u.name])}
    for a in authors{if has(a.at("email",default:"")){block([#a.name: #a.email])}}
    if corr!=none{block([*Corresponding author:* #corr.name#if has(corr.at("email",default:"")){[; #corr.email]}])}
    if has(g("correspondence_address")){block(g("correspondence_address"))}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sec([Present address],"present-address")
  }
  let titlepage()={
    title();byline()
    if named{sec([Acknowledgments],"acknowledgements");sec([Declaration of competing interests],"competing-interests")}
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+"."+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    if cuts.len()==0{heading[Appendix];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let harvest(c,hidden:false)=if has(c){
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<jal-art>])
      if not hidden{
        if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
        else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
        block([Figure supplied as a separate artwork file.])
      }
    }
    if hidden{
      set heading(bookmarked:false,outlined:false)
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jal-hidden-note>])}
      pdf.artifact(c)
    }else{c}
  }
  let references()=if has(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.5em)}
  if part=="title-page"{titlepage();return}
  if part=="declaration"{title();visible([Declaration of competing interests],"competing-interests");return}
  if part=="highlights"{title();sec([Highlights],"highlights");return}
  if part=="supplement"{sec([Supplementary material],"supplement");return}
  if part=="cover-letter"{title();if named{sec([Cover letter],"cover-letter")};return}
  if part=="figures"{
    harvest(s("body"),hidden:true);harvest(s("figures"),hidden:true);harvest(appendix(),hidden:true)
    context{for (i,a) in query(<jal-art>).map(x=>x.value).enumerate(){if i>0{pagebreak(weak:true)};align(center,a.body);if a.title!=none{block([#a.supplement #a.n. #a.title])};if a.translated!=none{block(a.translated)};if a.note!=none{block(a.note)};a.footnotes}}
    return
  }
  if part=="complete" and named{titlepage();pagebreak(weak:true);title()}
  else{title();byline()}
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if part=="main"{harvest(s("body"));harvest(s("figures"));harvest(s("tables"))}
  else{for k in ("body","figures","tables"){if has(s(k)){s(k)}}}
  visible([Ethical considerations],"ethics-statement")
  visible([Funding],"funding")
  visible([CRediT authorship contribution statement],"author-contributions")
  visible([Data availability],"data-availability")
  if not named{visible([Declaration of competing interests],"competing-interests")}
  visible([Declaration of generative AI and AI-assisted technologies in the writing process],"ai-disclosure")
  references()
  if part=="main"{harvest(appendix())}else{appendix()}
  if part=="complete"{
    sec([Highlights],"highlights");sec([Supplementary material],"supplement")
    if named{sec([Cover letter],"cover-letter")}
  }else{
    if has(s("highlights")){block([Highlights are supplied in a separate file.])}
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}
