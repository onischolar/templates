#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let part=g("document_part",d:"main")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.5pt),inset:5pt)
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return(c.at("alt",default:none),)}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  let alt-line(values,title)={
    let cap=number-text(title)
    let missing(v)=v in (none,"") or v==cap
    let alt=values.filter(v=>not missing(v)).dedup()
    if alt.len()>0{block([#strong[Alt text:] #alt.join("; ")])}
    if values.len()==0 or values.any(missing){block([#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  show: if part=="figures"{it=>it}else{oni-figures.with(layout:p=>{
    if p.above{p.captions;v(5pt);p.body}else{p.body;v(5pt);p.captions}
    if p.kind==image{alt-line(graphic-alt(p.body),p.title)}
    if p.note!=none{block(p.note)}
    p.footnotes
  })}
  let title()=block(width:100%,below:14pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let bib()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.5em)}
  let data()={
    heading(numbering:none)[Data availability]
    let val=if meta.is_blind{s("data-availability-blind")}else{s("data-availability")}
    if has(val){val}
  }
  let byline()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    let note=if has(g("author_positions")) or has(g("correspondence_address")) or corr!=none{[
      #if has(g("author_positions")){g("author_positions");parbreak()}
      #if corr!=none{[Correspondence: #corr.name. #corr.at("email",default:"")]}
      #if has(g("correspondence_address")){[ #g("correspondence_address")]}
    ]}
    let names=authors.map(a=>a.name).join(", ")
    {set footnote(numbering:n=>"*");if has(names){block([#names#if has(note){footnote(note)}])}}
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      if units.len()>0{block([#a.name: #units.join("; ")])}
    }
    if has(g("joint_first_authors")){block(g("joint_first_authors"))}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sec([Acknowledgements],"acknowledgements")
    sec([Funding],"funding")
    sec([Conflicts of interest],"conflicts")
    sec([Author contributions],"author-contributions")
  }
  let ai(level:2)=if has(s(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})){
    heading(level:level,numbering:none)[AI use disclosure]
    s(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})
  }
  let flow()={
    let c=s("body")
    let ns=if has(c){c.at("children",default:(c,))}else{()}
    let method-depth=none
    let done=false
    for e in ns{
      if e.func()==heading{
        let depth=e.at("depth",default:1)
        if method-depth!=none and depth<=method-depth and not done{ai(level:method-depth+1);done=true;method-depth=none}
        if not done and lower(number-text(e.body)) in ("methods","methodology","materials and methods","material and methods"){method-depth=depth}
      }
      e
    }
    if not done{ai(level:if method-depth!=none{method-depth+1}else{1})}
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
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    if cuts.len()==0{heading[Appendix];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let harvest(c,kind,hidden:false)=if has(c){
    show figure.where(kind:kind):f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<rev-art>])
    }
    if kind==table{show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<rev-art>]);c}
    else if hidden{
      set heading(bookmarked:false,outlined:false)
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rev-hidden-note>])}
      pdf.artifact(c)
    }
    else{c}
  }
  show footnote.entry:f=>context{if not query(<rev-hidden-note>).any(x=>x.value==f.note.location()){f}}
  let art-tail(kind)=context{
    for (i,a) in query(<rev-art>).map(x=>x.value).filter(v=>v.kind==kind).enumerate(){
      if kind==table or i>0{pagebreak(weak:true)}
      let cap=if a.title!=none{[#a.supplement #a.n. #a.title]}
      if kind==table and cap!=none{block(width:100%,sticky:true,cap)}
      align(center,a.body)
      if kind==image and cap!=none{block(cap);alt-line(graphic-alt(a.body),a.title)}
      if a.translated!=none{block(a.translated)}
      if a.note!=none{block(a.note)}
      a.footnotes
    }
  }
  let suppressed(c)=if has(c){
    set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading).or(figure).or(table).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rev-hidden-note>])}
    pdf.artifact(c)
  }
  if part=="title-page"{title();byline();return}
  if part=="cover-letter"{title();if not meta.is_blind{sec([Cover letter],"cover-letter");sec([AI use disclosure],"ai-disclosure")};return}
  if part=="figures"{harvest(s("body"),image,hidden:true);harvest(s("figures"),image,hidden:true);harvest(appendix(),image,hidden:true);art-tail(image);return}
  if part=="supplement"{appendix();sec([Supplementary material],"supplement");return}
  title()
  if not meta.is_blind{byline();if part=="complete"{pagebreak(weak:true);title()}}
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  harvest(flow(),table)
  if has(s("figures")){s("figures")}
  harvest(s("tables"),table)
  sec([Ethical considerations],if meta.is_blind{"ethics-statement-blind"}else{"ethics-statement"})
  data()
  bib()
  art-tail(table)
  if part=="complete"{appendix();sec([Supplementary material],"supplement");if not meta.is_blind{sec([Cover letter],"cover-letter")}}
  else{
    if has(s("appendix")){suppressed(appendix());block([Appendices are supplied as supplementary material.])}
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}
