#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let accepted=g("submission_stage",d:"initial")=="accepted"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let separate=mode in ("tables","figures")
  let complete=mode=="complete"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:g("paper",d:"us-letter"),margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:if accepted{15.6pt}else{8.7pt},spacing:6pt)
  set par.line(numbering:"1",numbering-scope:"page",number-align:left,number-clearance:10pt) if not accepted and mode in ("main","complete")
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set block(width:100%,above:6pt,below:6pt)
  set table(align:left+top,inset:4pt)
  let symbols=("*","†","‡","§","||","¶")
  set footnote(numbering:n=>symbols.at(calc.rem(n - 1,6))*calc.ceil(n/6))
  let tb-counter=counter("table-note")
  show footnote.entry:f=>context{
    if not query(<table-note>).any(m=>m.value.loc==f.note.location()) and not query(<body-endnote>).any(m=>m.value.loc==f.note.location()) and not query(<hidden-note>).any(m=>m.value==f.note.location()){f}
  }
  let table-body(body)=context{
    let owner=here()
    tb-counter.update(0)
    {
      show footnote:f=>context{
        tb-counter.step()
        context{
          let mark=numbering("a",tb-counter.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<table-note>]
        }
      }
      body
    }
    context{
      let notes=query(<table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:4pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
  }else{oni-figure-layout(p)})
  let shownum(f)=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
  let capture-figure(f)=context{
    let p=oni-parts(f)
    if p==none{p=(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    pdf.artifact([#metadata((kind:f.kind,n:shownum(f),supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let capture(content,hidden:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show footnote:f=>context{
      let n=counter(footnote).at(f.location()).first()
      let mark=symbols.at(calc.rem(n - 1,6))*calc.ceil(n/6)
      if hidden{pdf.artifact([#metadata(f.location())<hidden-note>])}
      else{[#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<body-endnote>]}
    }
    if hidden{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      pdf.artifact(content)
    }else{content}
  }
  let emit(kind,legends:false)=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0{heading(numbering:none,if kind==table{[Tables]}else if legends{[Figure legends]}else{[Figures]})}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind==image and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if kind!=table{x.footnotes}
    }
  }
  let endnotes()=context{
    let notes=query(<body-endnote>).map(m=>m.value)
    if notes.len()>0 or available("notes"){
      heading(numbering:none)[Notes]
      for n in notes{block(width:100%,above:6pt,[#super(n.mark) #n.body])}
      s("notes")
    }
  }
  let section(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let statement(t,k)=if has(safe(k)){heading(numbering:none,t);safe(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let marked=people.filter(x=>x.at("corresponding",default:false))
  let fallback=people.find(x=>has(x.at("email",default:"")))
  let corresponding(a)=a in marked or (marked.len()==0 and a==fallback)
  let front()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
    if accepted and has(g("running_title")){block([Short title: #g("running_title")])}
    if named{
      if people.len()>0{
        block(width:100%,align(center,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if corresponding(a){super("*")}]).join(", ")))
        for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
        for a in people{
          let details=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
          if details.len()>0 or corresponding(a){block([#a.name#if corresponding(a){[ (Corresponding author)]}#if details.len()>0{[: #details.join("; ")]}])}
        }
      }
      for (k,t) in (("correspondence_address",[Mailing address]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){
        if has(g(k)){block([#t: #g(k)])}
      }
      section([Contact details],"contact-details")
      section([Author note],"author-note")
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:if accepted{15.6pt}else{8.7pt},entry-spacing:6pt)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let ap=s("appendix")
    let parts=ap.at("children",default:(ap,))
    let starts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        if starts.len()==0{heading(level:1,[Appendix])}
        parts.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:parts.len())).join()
      }
    }
  }
  if mode=="title"{front();return}
  if mode=="cover"{heading(numbering:none)[Cover letter];if named{s("cover-letter")};return}
  if mode=="supplement"{section([Supplementary material],"supplementary");refs();return}
  if separate{
    capture(s("body"),hidden:true)
    capture(s("tables"),hidden:true)
    capture(s("figures"),hidden:true)
    capture(appendix(),hidden:true)
    emit(if mode=="figures"{image}else{table})
    return
  }
  front()
  section([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  section([Nomenclature],"notation")
  capture(s("body"))
  capture(s("tables"))
  capture(s("figures"))
  capture(appendix())
  if named{
    section([Acknowledgments],"acknowledgements")
    section([Conference presentation],"conference-acknowledgement")
  }
  statement([Data availability],"data-availability")
  statement([Competing interests],"competing-interests")
  statement([Author contributions],"author-contributions")
  statement([Funding],"funding")
  statement([AI declaration],"ai-declaration")
  refs()
  emit(table)
  emit(image,legends:accepted and not complete)
  section([Additional figure legends],"figure-legends")
  endnotes()
  if complete{
    if available("supplementary"){pagebreak(weak:true);section([Supplementary material],"supplementary")}
    if named and available("cover-letter"){pagebreak(weak:true);section([Cover letter],"cover-letter")}
  }else{
    if available("supplementary"){block([Supplementary material accompanies the manuscript separately. Use the supplementary-material export to include it.])}
    if named and available("cover-letter"){block([The cover letter accompanies the manuscript separately.])}
  }
}
