#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let part=m("document_part",d:"manuscript")
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:m("paper",d:"a4"),margin:30mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let flow(x)=if has(x){x;parbreak()}
  let field(t,k)=if has(s(k)){heading(numbering:none,t);flow(s(k))}
  let safe(k)=if blind{k+"-blind"}else{k}
  let title()={
    block(width:100%,below:15.6pt,[#if m("article_type",d:"original")=="systematic"{[Systematic review]}else{[Original article]}])
    if has(meta.title){block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong(meta.title))}
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
      if aff.len()>0{block(width:100%,aff.join("; "))}
      if has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
      if a.at("corresponding",default:false){
        block(width:100%,[Corresponding author: #a.name])
        for k in ("address","email","phone"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
        if has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
        if has(m("correspondence_fax")){block(width:100%,[Fax: #m("correspondence_fax")])}
      }
    }
    if not blind{field([Contact details],"contact-details");field([Funding],"funding");field([Previous presentation],"previous-presentation")}
    if has(m("short_title")){block(width:100%,[Running title: #m("short_title")])}
    if has(m("abstract_words")){block(width:100%,[Abstract word count: #m("abstract_words")])}
    if has(m("main_words")){block(width:100%,[Main text word count: #m("main_words")])}
  }
  let ab()={
    let keys=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or keys.any(x=>has(s(x.first()))){
      heading[Abstract]
      let supplied=keys.filter(x=>has(s(x.first())))
      let pieces=(s("abstract"),)+supplied.map(((k,label))=>[#strong(label): #s(k)])
      block(width:100%,pieces.filter(has).join([ ]))
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if has(s("appendix")){
    let parts=s("appendix")
    let pieces=if parts.has("children"){parts.children}else{(parts,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let record(f,hidden:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,number:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if not hidden{
      if f.kind==table{block(width:100%,[Table #n is placed after the references.])}
      else{block(width:100%,[Figure #n is supplied separately; see the figure legends after the tables.])}
    }
  }
  let bare(t,hidden:false)={
    pdf.artifact([#metadata((kind:table,number:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if not hidden{[Unnumbered table is placed after the references.]}])
  }
  let ethics()={
    field([Ethical statement],safe("ethics-approval"))
    field([Informed consent],if blind{"consent-blind"}else{"consent-participate"})
    field([AI use disclosure],safe("ai-declaration"))
  }
  let contents()={
    let b=s("body")
    let pieces=if not has(b){()}else if b.has("children"){b.children}else{(b,)}
    let sections=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]))
    let matches(k,x)=x.func()==heading and x.at("depth",default:1)==1 and number-text(x.body).match(regex(if k=="methods"{"(?i)^(methods?|materials and methods|methodology)$"}else{"(?i)^"+k+"$"}))!=none
    for (i,(k,label)) in sections.enumerate(){
      if has(s(k)) or k=="methods" and (has(s(safe("ethics-approval"))) or has(s(if blind{"consent-blind"}else{"consent-participate"})) or has(s(safe("ai-declaration")))){
        let at=pieces.position(x=>matches(k,x))
        let content=if k=="methods"{parbreak()+s(k)+parbreak()+ethics()+parbreak()}else{parbreak()+s(k)+parbreak()}
        if at!=none{pieces.insert(at+1,content)}
        else{
          let after=sections.slice(i+1).map(x=>x.first())
          let stop=pieces.position(x=>after.any(q=>matches(q,x)))
          pieces.insert(if stop==none{pieces.len()}else{stop},parbreak()+heading(label)+content)
        }
      }
    }
    flow(pieces.join())
    if has(s("conclusion")) or has(s("conclusions")){flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))}
    flow(s("tables"));flow(s("figures"))
  }
  let capture(hidden:false, appendix-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>record(f,hidden:hidden)
    show table:t=>bare(t,hidden:hidden)
    if hidden{
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      let source={contents();appendix()}
      if part=="tables"{source}else{pdf.artifact(source)}
    }else{if appendix-only{appendix()}else{contents()}}
  }
  show footnote.entry:e=>context{if not query(<source-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.origin==e.note.location()){e}}
  let display-notes=counter("display-note")
  let replay(kind,legends:false)=context{
    for (i,p) in query(<submission-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      let caption=if p.number!=none{block(width:100%,sticky:kind==table,[#strong[#p.supplement #p.number.] #p.title])}
      if kind==table{caption}
      if not legends{
        if kind==table{
          display-notes.update(0)
          {
            show footnote:f=>context{
              display-notes.step()
              context{let n=display-notes.get().first();[#super(numbering("a)",n))#metadata((key:i,n:n,body:f.body,origin:f.location()))<table-note>]}
            }
            align(center,p.body)
          }
          for x in query(<table-note>).map(m=>m.value).filter(x=>x.key==i){block(width:100%,[#super(numbering("a)",x.n)) #x.body])}
        }else{align(center,p.body)}
      }
      if kind==image{caption}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      if p.footnotes!=none and not legends{p.footnotes}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12pt)}
    else{flow(s("bib_manual"))}
  }
  if part=="title"{set page(numbering:none);title();return}
  if part=="supplement"{heading[Supplementary materials];flow(s("supplementary"));field([Supplementary captions],"supplementary-caption");refs();return}
  if part in ("tables","figures"){
    set footnote.entry(separator:none)
    capture(hidden:true)
    replay(if part=="tables"{table}else{image})
    return
  }
  if not blind{
    {set page(numbering:none);title();pagebreak(weak:true)}
    counter(page).update(1)
  }
  ab()
  capture()
  if not blind{
    let orcids=people.filter(a=>has(a.at("orcid",default:"")))
    if orcids.len()>0 or has(s("orcid-ids")){heading[ORCID];for a in orcids{let o=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid};block([#a.name: #link(o)])};flow(s("orcid-ids"))}
  }
  field([Conflict of interest],safe("conflict-of-interest"))
  field([Data availability],safe("data-availability"))
  if not blind{field([Acknowledgments],"acknowledgements");field([Funding],"funding")}
  else{field([Funding],"funding-blind")}
  capture(appendix-only:true)
  if has(s("supplementary")) or has(s("supplementary-caption")){
    if part=="complete"{field([Supplementary materials],"supplementary");field([Supplementary captions],"supplementary-caption")}
    else{block(width:100%,[Supplementary material is supplied as a separate file.])}
  }
  if not blind{field([Authors’ contributions],"author-contributions")}
  refs()
  context{if query(<submission-art>).any(x=>x.value.kind==table and x.value.number==none){block(width:100%,[The unnumbered tables are included below.])}}
  context{if query(<submission-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}}
  context{if query(<submission-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading[Figure legends];replay(image,legends:true);flow(s("figure-legends"))}}
  if part=="complete"{
    context{if query(<submission-art>).any(x=>x.value.kind==image){pagebreak(weak:true);replay(image)}}
  }
}
