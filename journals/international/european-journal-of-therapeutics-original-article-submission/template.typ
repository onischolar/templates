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
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",flipped:mode=="tables",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+20.7pt,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:lead+20.7pt,below:lead,upper(h.body))
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt),stroke:0.5pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt,justify:false)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead+20.7pt,sticky:true,align(center,strong(value)))}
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
  let declare(label,value,fallback:none)=pair(label,if has(value){value}else if has(fallback){fallback}else{[Not specified.]})
  let support()=if named{
    declare([Acknowledgments],s("acknowledgements"))
    declare([Funding],s("funding"),fallback:fund)
    declare([Conflict of Interest],s("competing-interests"),fallback:conflict-value)
    declare([Informed Consent],s("consent"))
    declare([Data Availability Statement],s("data-availability"))
    declare([Ethical Approval],s("ethics"))
    declare([Author Contributions],s("author-contributions"))
    declare([Author Statement Regarding the Use of Artificial Intelligence-Enhanced Tools],s("ai-declaration"),fallback:ai-value)
    declare([Preprint Statement],s("preprint"))
  }
  let title-page()={
    set par(leading:1.8pt,spacing:7pt,justify:true)
    if has(meta.title){block(width:100%,below:12pt,strong(meta.title))}
    if named and authors.len()>0{
      [#authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])]
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    }
    pair([Article Type],[Original Article])
    pair([Running title],g("short_title"))
    pair([Word count],g("word_count"))
    if named{
      pair([Prior presentation],s("presentation"))
      support()
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
      }
      pair([Address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Email],g("correspondence_email"))}
      pair([Academic degrees],g("author_degrees"))
      if authors.len()>0{heading(numbering:none,[Authors])}
      for a in authors {
        strong(a.name);parbreak()
        for u in units(a){u;parbreak()}
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
      }
      field([Additional author contact details],s("author-contacts"))
    }
  }
  let abstracts()={
    set par(spacing:lead)
    let groups=(([Objective],"abstract-objective"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusion],"abstract-conclusion"))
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
  let destination(kind)=if mode=="complete"{[is included after the reference list.]}else if kind==table{[is submitted separately. Select Separate tables to review it.]}else{[is submitted separately. Select Separate figures to review it.]}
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
      if mode in ("tables","figures") and i>0 and not legend{pagebreak(weak:true)}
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
  if mode=="title-page"{title-page()}
  else if mode=="main-points"{title(value:[Main Points]);title();s("main-points")}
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
    if named and mode=="complete" and (authors.len()>0 or ("acknowledgements","funding","competing-interests","author-contributions","ethics").any(k=>has(s(k)))){title-page();pagebreak(weak:true)}
    title()
    if named and mode!="complete"{
      for a in authors{a.name;parbreak()}
      for u in orgs{u;parbreak()}
    }
    abstracts()
    capture(sections())
    capture({s("tables");s("figures")},notices:false)
    field([Data availability],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    field([Declaration of generative AI use],ai-value)
    if has(conflict-value){field([Conflict of interest],conflict-value)}
    if meta.is_blind{field([Funding],s("funding-blind"))}
    if named and mode!="complete" and ("acknowledgements","funding","author-contributions","preprint","author-contacts","presentation").any(k=>has(s(k))){[Title-page declarations are included in the separate Title page export.];parbreak()}
    refs()
    if mode=="complete"{replay(table)}
    else{context if query(<art-item>).any(m=>m.value.kind==table){[Tables are supplied separately. Choose Separate tables.];parbreak()}}
    if mode!="complete"{context if query(<art-item>).any(m=>m.value.kind==image){heading(numbering:none,[Figure Legends])}}
    replay(image,legend:mode!="complete")
    field([Figure legends],s("figure-legends"))
    if mode=="complete"{field([Main Points],s("main-points"));supplement();if named{field([Cover letter],s("cover-letter"));field([AI disclosure in cover letter],s("ai-cover"))}}
    else if has(s("main-points")){[Main points are supplied separately. Choose Main points.];parbreak()}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){block(width:100%,above:lead,[#[Supplementary material is provided separately. Choose Supplementary material.]])}
  }
}
