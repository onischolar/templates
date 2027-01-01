#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right) if g("line_numbers",d:"on")=="on" and part in ("main","main-separate-tables","complete")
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
  let stmt(k,t,required:false)=if has(safe(k)) or required{heading(numbering:none,t);safe(k)}
  let title-line()=block(width:100%,below:12pt,sticky:true,strong(meta.title))
  let author-info()=if not meta.is_blind{
    if has(s("author-byline")){s("author-byline")}
    else if has(g("author_byline")){block(g("author_byline"))}
    else {
      for a in authors{
        block(a.name)
        for u in a.affiliation_list{block(u.name)}
      }
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([Correspondence: #corr.name#if has(corr.at("email",default:"")){[, #corr.email]}])}
    if has(g("correspondence_address")){block(g("correspondence_address"))}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
  }
  let front()={
    title-line()
    block([Manuscript type: #if article=="systematic"{[Systematic review / meta-analysis]}else{[Original article]}])
    author-info()
    for (k,label) in (("running_title",[Running title]),("page_count",[Pages]),("figure_table_count",[Figures / tables]),("abstract_word_count",[Abstract word count]),("main_word_count",[Main text word count])){
      if has(g(k)){block([#label: #g(k)])}
    }
    if not meta.is_blind and has(g("conference_details")){block([Conference details: #g("conference_details")])}
    if has(g("trial_registration")){block([Registration: #g("trial_registration")])}
    stmt("funding",[Financial support]);stmt("competing-interests",[Conflicts of interest])
    if not meta.is_blind{sec("cover-letter",[Covering letter])}
    if has(safe("ai-writing")) or has(safe("ai-methods")){
      heading(numbering:none)[AI disclosure]
      if has(safe("ai-writing")){safe("ai-writing")}
      if has(safe("ai-methods")){safe("ai-methods")}
    }
  }
  let abstract()={
    let ks=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or ks.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract];s("abstract")
      for (k,l) in ks{if has(s(k)){block([#strong(l): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if (article=="original" and (has(s("body")) or has(s("abstract")))) or ("summary-known","summary-new","summary-impact").any(k=>has(s(k))){
      heading(numbering:none)[Summary Box]
      for (h,k) in (([What is known?],"summary-known"),([What is new?],"summary-new"),([What is the impact?],"summary-impact")){
        heading(level:2,numbering:none,h);s(k)
      }
    }
  }
  let ai-method()=if has(safe("ai-methods")){heading(numbering:none,level:2)[AI disclosure];safe("ai-methods")}
  let methods-end()={
    if has(safe("ethics-statement")){heading(numbering:none,level:2)[Ethics approval];safe("ethics-statement")}
    if has(g("prospero_registration")){block([Review registration: #g("prospero_registration")])}
    ai-method()
  }
  let method-exists()={let b=s("body");let ns=if has(b){b.fields().at("children",default:(b,))}else{()};ns.any(e=>e.func()==heading and e.fields().at("depth",default:0)==1 and e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology]))}
  let body()={
    let b=s("body");let ns=if has(b){b.fields().at("children",default:(b,))}else{()};let inside=false;let done=false
    for e in ns{if e.func()==heading and e.fields().at("depth",default:0)==1{if inside and not done{methods-end();done=true};inside=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])};e}
    if inside and not done{methods-end()}
    if not method-exists() and (has(safe("ethics-statement")) or has(g("prospero_registration"))){methods-end()}
  }
  let declarations()={
    if (not meta.is_blind and has(s("acknowledgements"))) or has(safe("ai-writing")) or (not method-exists() and has(safe("ai-methods")) and not (has(safe("ethics-statement")) or has(g("prospero_registration")))){
      heading(numbering:none)[Acknowledgements]
      if not meta.is_blind{s("acknowledgements")}
      if has(safe("ai-writing")){heading(numbering:none,level:2)[AI disclosure: writing assistance];safe("ai-writing")}
      if not method-exists() and not (has(safe("ethics-statement")) or has(g("prospero_registration"))){ai-method()}
    }
    stmt("funding",[Financial disclosure],required:has(s("body")))
    stmt("competing-interests",[Conflict of interest],required:has(s("body")))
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
          let k=counter("lww-table-note").get().first();let marks=("*","†","‡","§","||","¶");let mark=marks.at(calc.rem(k - 1,6))*int(calc.floor((k - 1)/6)+1)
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
      if not legend and (i>0 or tail){pagebreak(weak:true)}
      if kind==table{table-notes({if cap!=none{block(width:100%,below:6pt,sticky:true,cap)};x.body;if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)}})}
      else{
        if not legend{align(center,x.body)}
        if cap!=none{block(width:100%,above:6pt,cap)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if not legend{x.footnotes}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    let d=s("appendix");let ns=d.fields().at("children",default:(d,));let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if starts.len()==0{heading[Appendix];d}else{for (i,st) in starts.enumerate(){ns.at(st);let stop=starts.at(i+1,default:ns.len());((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join()}}
  }
  let graph()={
    if has(s("graphical-abstract")){
      show figure.where(kind:image):f=>context{let p=oni-parts(f);if p==none{f.body;if f.caption!=none{block(f.caption.body)}}else{p.body;if p.title!=none{block(p.title)};if p.note!=none{block(p.note)};p.footnotes}}
      s("graphical-abstract")
    }
    s("graphical-abstract-summary")
  }
  if part=="title-page"{front();return}
  if part=="concise-summary"{sec("concise-summary",[Concise summary]);return}
  if part=="graphical-abstract"{graph();return}
  if part=="supplement"{sec("supplement",[Supplemental digital content]);return}
  if part in ("figures","tables"){
    capture({body();s("figures");s("tables");appendix()},hidden:true)
    art(if part=="figures"{image}else{table});return
  }
  if part=="complete"{front();pagebreak(weak:true)}
  title-line();if not meta.is_blind{author-info()};abstract()
  capture({body();s("figures");s("tables");appendix()})
  declarations()
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.5em)}else{s("bib_manual")}}
  if part!="main-separate-tables"{art(table,tail:true)}
  context if query(<lww-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];art(image,legend:true);s("figure-legends")}
  if part=="complete"{art(image,tail:true);sec("supplement",[Supplementary material]);sec("concise-summary",[Concise summary]);if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){heading(numbering:none)[Graphical Abstract];graph()}}
}
