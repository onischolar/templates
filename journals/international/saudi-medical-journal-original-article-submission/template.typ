#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  set footnote(numbering:n=>("*","†","‡","§").at(calc.rem(n - 1,4))* (calc.floor((n - 1)/4)+1))
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(center,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[No funding was received.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let ai-note=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let ai-value=if has(ai-note){ai-note}else if g("ai_status")=="none"{[No AI or LLM tools were used in preparing this manuscript.]}
  let support()=if named{
    field([Acknowledgements],s("acknowledgements"))
    field([Funding],s("funding"))
    field([Conflict of interest],conflict-value)
    field([AI disclosure],ai-value)
  }
  let title-page()={
    title()
    if named{
      let degrees=if has(g("author_degrees")){g("author_degrees").split(regex(";\\s*"))}else{()}
      for (i,a) in authors.enumerate(){[#a.name#if degrees.len()==authors.len() and has(degrees.at(i)){[, #degrees.at(i)]}];parbreak()}
      if degrees.len()!=authors.len(){pair([Highest degrees],g("author_degrees"))}
      field([Disclaimer],s("disclaimer"))
      field([AI disclosure],ai-value)
    }
    pair([Running title],g("short_title"))
    pair([Word count],g("word_count"))
  }
  let contacts()=if named and (authors.len()>0 or has(g("correspondence_address")) or has(g("correspondence_position"))){
    heading(numbering:none,[Author affiliations and correspondence])
    for a in authors{
      if units(a).len()>0{pair(a.name,units(a).join([; ]))}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      pair([Corresponding author],a.name)
      pair([Email],a.at("email",default:""))
      pair([ORCID],a.at("orcid",default:""))
    }
    pair([Current position and affiliation],g("correspondence_position"))
    pair([Address],g("correspondence_address"))
    pair([Telephone],g("correspondence_phone"))
    pair([Mobile],g("correspondence_mobile"))
    if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Email],g("correspondence_email"))}
    field([Additional author contact details],s("author-contacts"))
  }
  let arabic-content=has(s("abstract-ar")) or ("abstract-ar-objective","abstract-ar-methods","abstract-ar-results","abstract-ar-conclusion").any(k=>has(s(k)))
  let arabic-abstract()=if arabic-content{
    set text(lang:"ar",dir:rtl)
    set align(right)
    heading(numbering:none,[الملخص])
    if has(s("abstract-ar")){s("abstract-ar");parbreak()}
    for (label,k) in (([الأهداف],"abstract-ar-objective"),([الطرق],"abstract-ar-methods"),([النتائج],"abstract-ar-results"),([الخلاصة],"abstract-ar-conclusion")){
      pair(label,s(k))
    }
  }
  let abstracts()={
    set par(spacing:lead)
    let groups=(([Objectives],"abstract-objective"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusion],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{
        if has(s(k)) or (k=="abstract-objective" and has(s("abstract-background"))){
          pair(label,[#s(k) #if k=="abstract-objective"{s("abstract-background")}])
        }
      }
      if has(s("abstract-conclusions")) and not has(s("abstract-conclusion")){pair([Conclusion],s("abstract-conclusions"))}
    }
    pair([Clinical trial registration],g("trial_registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],)),([Materials and Methods],"methods",([Patients and Methods],[Materials and Methods],[Material and Methods],[Methods])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Limitations of the Study],"limitations",([Limitations of the Study],[Study Limitations],[Limitations])),([Conclusion],"conclusion",([Conclusion],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      field([Statistics],s("statistics"),level:2)
      field([AI in the research],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
      pair([Trial registration],g("trial_registration"))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table or mode=="complete"{[is included after the reference list.]}else{[is submitted separately. Select Separate figures to review it.]}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (mode in ("tables","figures") and i>0 or kind==table and mode in ("main","complete")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{cap;p.body}
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none{block(p.translated)}
      if not legend or mode in ("main","legends"){
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #[Appendix] #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#[Appendix]]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A1",letter,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field([Supplementary material],s("supplementary"))}
  }
  if mode=="title-page"{title-page();if named and authors.len()>0{pagebreak(weak:true);contacts()}}
  else if mode=="arabic-abstract"{arabic-abstract()}
  else if mode=="cover"{
    title(value:[Cover letter])
    title()
    if named{
      field([Cover letter],s("cover-letter"))
      field([Prior presentation],s("presentation"))
      if has(s("ai-cover")){field([AI disclosure],s("ai-cover"))}
      else{field([AI use in research],s("ai-methods"));field([AI writing assistance],s("ai-declaration"))}
      support()
    }
  }
  else if mode=="supplement"{set page(numbering:none);title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode=="legends"{field([Figure legends],s("figure-legends"))}
  }
  else{
    title-page()
    let body-present=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","body","introduction","methods","results","discussion","conclusion","bibliography","bib_manual","tables","figures","figure-legends","acknowledgements","funding","competing-interests","data-availability","author-contributions").any(k=>has(s(k))) or arabic-content
    if named and (authors.len()>0 or has(g("correspondence_address")) or has(g("correspondence_position"))){pagebreak(weak:true);contacts()}
    if body-present{
      pagebreak(weak:true)
      abstracts()
      arabic-abstract()
      capture(sections())
      capture({s("tables");s("figures")},notices:false)
      if named{field([Acknowledgment],s("acknowledgements"));field([Funding],fund);field([Author contributions],s("author-contributions"))}
      else{field([Funding],s("funding-blind"))}
      field([Conflict of interest],conflict-value)
      field([Data availability],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
      if meta.is_blind{field([AI disclosure],ai-value)}
      refs()
      replay(table)
      context if has(s("figure-legends")) or query(<art-item>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figure legends])}
      replay(image,legend:mode!="complete")
      field([Figure legends],s("figure-legends"))
    }
    if mode=="complete"{supplement();if named{field([Cover letter],s("cover-letter"));field([AI use in cover letter],s("ai-cover"));field([Prior presentation],s("presentation"))}}
    else if has(s("appendix")) or has(s("supplementary")){block(width:100%,above:lead,[Appendices and supplementary material are supplied separately. Choose Supplementary material.])}

  }
}
