#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let typ=g("article_type",d:"original")
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show:oni-figures
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}

  let title-line()=block(width:100%,below:12pt,sticky:true,strong(meta.title))
  let title-disclosures()={
    let funding=has(safe("funding")) or g("funding_status")=="none"
    let conflict=has(safe("competing-interests")) or g("conflict_status")=="none"
    if funding or conflict{
      heading(numbering:none)[Conflicts of Interest and Source of Funding:]
      if conflict{if has(safe("competing-interests")){safe("competing-interests")}else{[Conflicts of interest: none declared.]}}
      if funding{if has(safe("funding")){safe("funding")}else{[Funding: none declared.]}}
    }
  }
  let front()={
    title-line()
    if not meta.is_blind{
      if has(s("author-byline")){s("author-byline")}
      else if has(g("author_byline")){block(g("author_byline"))}
      else{for a in authors{block(a.name);for u in a.affiliation_list{block(u.name)};if has(a.at("email",default:"")){block(a.email)}}}
      sec("author-details",[Author details])
      title-disclosures()
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      if corr!=none or has(g("correspondence_address")){
        heading(numbering:none)[Correspondence]
        if corr!=none{block(corr.name)}
        if has(g("correspondence_address")){block(g("correspondence_address"))}
        if corr!=none and has(corr.at("email",default:"")){block(corr.email)}
      }
      sec("disclaimer",[Disclaimers])
    }
    if meta.is_blind{title-disclosures()}
    if not meta.is_blind and has(s("acknowledgements")){pagebreak(weak:true);sec("acknowledgements",[Acknowledgements])}
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    if has(s("abstract")){s("abstract")}
    let fields=if typ in ("original","brief"){
      (("abstract-purpose","Purpose"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    }else{
      (("abstract-purpose","Purpose"),("abstract-key-points","Summary of Key Points"),("abstract-conclusions","Conclusions"),("abstract-recommendations","Recommendations for Clinical Practice"))
    }
    for (k,t) in fields{block([#strong(t): #if has(s(k)){s(k)}])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let evidence()={
    let rows=(("evidence-before","Prior evidence"),("evidence-added","Added evidence"),("evidence-implications","Implications"))
    if has(s("body")) or has(s("evidence-adds")) or rows.any(r=>has(s(r.first()))){
      let general=if has(s("evidence-adds")){(s("evidence-adds"),)}else{()}
      let cells=([#strong[What This Evidence Adds]],)+general+rows.map(r=>[#strong(r.last()) #linebreak() #if has(s(r.first())){s(r.first())}])
      table(columns:1,align:left+top,stroke:.5pt,..cells)
    }
  }
  let body()=s("body")
  let declarations()={
    if has(safe("author-contributions")){heading(numbering:none)[Author Contributions];safe("author-contributions")}
    if has(safe("ethics-statement")){heading(numbering:none)[Ethics statement];safe("ethics-statement")}
    if has(safe("ai-disclosure")){heading(numbering:none)[AI disclosure];safe("ai-disclosure")}
  }
  show footnote.entry:f=>context{if not query(<lww-note>).any(m=>m.value.loc==f.note.location()) and not query(<hidden-lww-note>).any(m=>m.value==f.note.location()){f}}
  let capture(content,hidden:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<lww-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<lww-art>])
    if hidden{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-lww-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-notes(c)=context{
    let start=here()
    counter("lww-table-note").update(0)
    {
      show footnote:f=>{
        counter("lww-table-note").step()
        context{
          let marks=("*","†","‡","§","||","**","††")
          let i=counter("lww-table-note").get().first()-1
          let mark=marks.at(i,default:numbering("a",i+1))
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<lww-note>]
        }
      }
      c
    }
    context{
      let notes=query(selector(<lww-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  let art(kind,legend:false,tail:false)=context{
    for (i,x) in query(<lww-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let cap=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legend and (i>0 or (i==0 and tail)){pagebreak(weak:true)}
      if kind==table and legend{if cap!=none{block(width:100%,below:6pt,cap)};if x.note!=none{block(x.note)}}
      else if kind==table{table-notes({if cap!=none{block(width:100%,below:6pt,sticky:true,cap)};x.body;if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)}})}
      else{
        if not legend{align(center,x.body)}
        if cap!=none{block(width:100%,above:6pt,cap)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if not legend{x.footnotes}
      }
    }
  }
  let hidden-content(c)={
    set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect).or(figure).or(table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-lww-note>])}
    pdf.artifact(c)
  }
  let appendix(full:true)=if has(s("appendix")){
    let d=s("appendix")
    let ns=d.fields().at("children",default:(d,))
    let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(supplement:[Supplemental Digital Content],numbering:(..n)=>if n.pos().len()==1{[Supplemental Digital Content #numbering("1",n.pos().first())]}else{numbering("1.1",..n.pos())})
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[Figure])
    show figure.where(kind:table):set figure(numbering:"S1",supplement:[Table])
    if starts.len()==0{
      heading[Supplemental material]
      if full{d}else{hidden-content(d)}
    }else{
      for (i,st) in starts.enumerate(){
        ns.at(st)
        let stop=starts.at(i+1,default:ns.len())
        let rest=((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join()
        if full{rest}else{hidden-content(rest)}
      }
    }
  }
  if part=="title-page"{front();return}
  if part=="cover-letter"{
    title-line()
    if not meta.is_blind{
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      if corr!=none{block([Corresponding author: #corr.name]);if has(corr.at("email",default:"")){block(corr.email)}}
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      sec("cover-letter",[Cover letter])
    }
    return
  }
  if part=="supplement"{appendix();sec("supplement",[Supplemental digital content]);return}
  if part in ("figures","tables"){
    capture({body();s("figures");s("tables")},hidden:true)
    art(if part=="figures"{image}else{table});return
  }
  if not meta.is_blind{front();pagebreak(weak:true)}
  else{title-line()}
  abstract()
  evidence()
  capture({body();s("figures");s("tables")})
  if part!="complete" and has(s("appendix")){appendix(full:false)}
  if meta.is_blind{title-disclosures()}
  declarations()
  if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  context if query(<lww-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none)[Figure Legends]
    art(image,legend:true)
    s("figure-legends")
  }
  if part=="complete"{
    art(table,tail:true)
    art(image,tail:true)
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    sec("supplement",[Supplemental digital content])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }
}
