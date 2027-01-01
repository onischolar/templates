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
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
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
  let funding()=if has(safe("funding")){safe("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial or not-for-profit sectors.]}
  let stmt(k,t,required:false)={let c=if k=="funding"{funding()}else{safe(k)};if has(c) or (required and not meta.is_blind){heading(numbering:none,t);c}}
  let title-line()=block(width:100%,below:12pt,sticky:true,strong(meta.title))
  let front()={
    title-line()
    if authors.len()>0{
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{corr=(c,)}}
      block(above:4pt,below:6pt,authors.map(a=>{
        let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
        [#a.name#if ix.len()>0{super(ix.map(str).join(","))}#if a in corr{super(sym.ast)}]
      }).join(", "))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u.name])}
      for a in authors{if has(a.at("email",default:"")){block([#if a in corr{[Correspondence: ]}#a.name, #a.email])};if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}}
      if has(g("correspondence_address")){block(g("correspondence_address"))}
      if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    }
    if not meta.is_blind{sec("disclaimer",[Disclaimers])}
    stmt("funding",[Funding source],required:has(s("body")))
    stmt("competing-interests",[Conflicts of Interest],required:has(s("body")))
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
  }
  let abstract()={
    let ks=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or ks.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract];s("abstract")
      for (k,l) in ks{if has(s(k)){if article=="review"{block(s(k))}else{block([#strong(l): #s(k)])}}}
    }
    if has(g("trial_registration")){block([Registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let body()={
    if has(s("body")){s("body")}
    sec("conclusion",[Conclusions])
  }
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    stmt("ethics-statement",[Ethical statement],required:has(s("body")));stmt("competing-interests",[Conflicts of interest],required:has(s("body")));stmt("funding",[Funding source],required:has(s("body")));stmt("data-availability",[Data availability statement],required:has(s("body")));stmt("author-contributions",[Author contributions],required:has(s("body")));stmt("ai-disclosure",[Declaration of generative AI in scientific writing])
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
          let mark=numbering("a",counter("lww-table-note").get().first())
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
  if part=="title-page"{front();return}
  if part=="supplement"{sec("supplement",[Supplemental digital content]);return}
  if part in ("figures","tables"){
    capture({body();s("figures");s("tables");appendix()},hidden:true)
    art(if part=="figures"{image}else{table});return
  }
  front()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  abstract()
  capture({body();s("figures");s("tables");appendix()})
  declarations()
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.5em)}else{s("bib_manual")}}
  if part!="main-separate-tables"{art(table,tail:true)}
  context if query(<lww-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];art(image,legend:true);s("figure-legends")}
  if part=="complete"{art(image,tail:true);sec("supplement",[Supplemental Digital Content])}
}
