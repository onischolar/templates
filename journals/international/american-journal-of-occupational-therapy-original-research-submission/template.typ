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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:6):set block(width:100%,above:lead,below:lead,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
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
  let declarations()=if named{
    heading(numbering:none,[Statements and Declarations])
    let values=(([Ethical considerations],s("ethics")),([Consent to participate],s("consent")),([Consent for publication],s("consent-publication")),([Declaration of conflicting interest],conflict-value),([Funding statement],fund),([Data availability],s("data-availability")))
    for (label,value) in values{
      heading(level:2,numbering:none,label)
      if has(value){value}else{[Not applicable]}
      parbreak()
    }
    field([Acknowledgements],s("acknowledgements"))
    heading(numbering:none,[Author Contributions])
    if has(s("author-contributions")){s("author-contributions");parbreak()}
    field([Use of Artificial Intelligence Statement],ai-value)
  }
  let title-page(full:false)={
    show heading:set align(left)
    if full{heading(numbering:none,[Title]);if has(meta.title){meta.title;parbreak()}}else{title()}
    if named{
      let degrees=if has(g("author_degrees")){g("author_degrees").split(regex(";\s*"))}else{()}
      if full and authors.len()>0{heading(numbering:none,[Authors])}
      for (i,a) in authors.enumerate(){
        a.name
        if degrees.len()==authors.len() and has(degrees.at(i)){[, #degrees.at(i)]}
        parbreak()
      }
      if degrees.len()!=authors.len(){pair([Academic credentials],g("author_degrees"))}
      if full and orgs.len()>0{heading(numbering:none,[Author affiliations])}
      for a in authors{for u in units(a){[#a.name — #u];parbreak()}}
      if full{
        for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([ORCID],a.at("orcid",default:""))}
        pair([Telephone],g("correspondence_phone"))
        pair([Correspondence email],g("correspondence_email"))
        pair([Mailing address],g("correspondence_address"))
        field([Additional author contacts],s("author-contacts"))
        field([Prior presentation],s("presentation"))
        declarations()
        pair([Clinical trial registration],g("trial_registration"))
        pair([Trial registry URL],g("trial_registry_url"))
      }
    }
    if full{pair([Word count],g("word_count"))}
  }
  let plain()={
    field([Plain language title],s("plain-language-title"))
    field([Plain language summary],s("plain-language-summary"))
  }
  let abstracts()={
    let groups=(([Importance],"abstract-background"),([Objective],"abstract-objective"),([Design],"abstract-design"),([Setting],"abstract-setting"),([Participants],"abstract-participants"),([Intervention],"abstract-intervention"),([Outcomes and Measures],"abstract-outcomes"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions and Relevance],"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-conclusions")){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{pair(label,s(k))}
      pair([Conclusions and Relevance],s("abstract-conclusions"))
      pair([Clinical trial registration],g("trial_registration"))
      pair([Trial registry URL],g("trial_registry_url"))
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    if mode=="complete"{plain()}
    else if has(s("plain-language-title")) or has(s("plain-language-summary")){[Enter the plain language title and summary in the submission system. Choose Plain language summary to view them.];parbreak()}
  }
  let sections()={
    set par(first-line-indent:.5in,spacing:lead)
    let body=if has(s("body")){oni-run-in-headings(s("body"))}else{[]}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],)),([Method],"methods",([Patients and Methods],[Materials and Methods],[Material and Methods],[Methods])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Limitations of the Study],"limitations",([Limitations of the Study],[Study Limitations],[Limitations])),([Future research],"future-research",([Future research],)),([Implications for Occupational Therapy Practice],"implications",([Implications for Occupational Therapy Practice],)),([Conclusion],"conclusion",([Conclusion],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field([Ethical approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}),level:2)
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}),level:2)
      if meta.is_blind{field([Consent for publication],s("consent-publication-blind"),level:2)}
      field([Statistics],s("statistics"),level:2)
      field([AI in the research],s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}),level:2)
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
    let emitted=()
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      let group=idx.position(v=>v==i)
      if group!=none and group>2{
        for n in range(2,group){if idx.at(n)==none and n not in emitted{field(groups.at(n).first(),s(groups.at(n).at(1)));emitted.push(n)}}
      }
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    parbreak()
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none and i not in emitted{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{[is included after the reference list.]}else{[is supplied separately. Choose Separate figures.]}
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
    set par(leading:if legend{lead}else{1.8pt},spacing:if legend{lead}else{1.8pt},first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (mode in ("tables","figures") and i>0 or kind in (table,image) and mode in ("main","complete")) and not legend{pagebreak(weak:true)}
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
    if not appendix-only{field([Supplementary material],s("supplementary"));field([Reporting checklist],s("reporting-checklist"))}
  }
  if mode=="title-page"{title-page(full:true)}
  else if mode=="plain-language"{title();plain()}
  else if mode=="cover"{
    title(value:[Cover letter])
    title()
    if named{
      field([Cover letter],s("cover-letter"))
      field([Prior presentation],s("presentation"))
      if has(s("ai-cover")){field([AI disclosure],s("ai-cover"))}
      else{field([AI use in research],s("ai-methods"));field([AI writing assistance],s("ai-declaration"))}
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
    let private-present=authors.len()>0 or ("ethics","consent","consent-publication","competing-interests","funding","data-availability","acknowledgements","author-contributions","ai-declaration","author-contacts","presentation").any(k=>has(s(k))) or ("correspondence_address","correspondence_phone","correspondence_email","author_degrees","trial_registration","word_count").any(k=>has(g(k)))
    title-page(full:mode=="complete" or (named and private-present))
    let content-present=(("body","abstract","abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions","introduction","methods","results","discussion","conclusion","implications","bibliography","bib_manual","tables","figures","appendix","supplementary","reporting-checklist","plain-language-summary","plain-language-title").any(k=>has(s(k))))
    if content-present{
      pagebreak(weak:true)
      set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},number-align:left,numbering-scope:"document",number-clearance:10pt)
      show par.line:set text(size:8pt)
      show table:set par.line(numbering:none)
      show figure:set par.line(numbering:none)
      abstracts()
      capture(sections())
      capture({s("tables");s("figures")},notices:false)
      refs()
      replay(table)
      if mode=="complete"{replay(image)}
      else{context if query(<art-item>).any(m=>m.value.kind==image){heading(numbering:none,[Figure legends]);replay(image,legend:true);[Figures are submitted as separate files. Choose Separate figures.];parbreak()}}
      field([Figure legends],s("figure-legends"))
      if has(s("appendix")){supplement(appendix-only:true)}
      if mode=="complete"{field([Supplementary material],s("supplementary"));field([Reporting checklist],s("reporting-checklist"))}
      else if has(s("supplementary")) or has(s("reporting-checklist")){[Supporting material and reporting checklists are uploaded separately. Choose Supplementary material.];parbreak()}
      if mode=="complete" and named{field([Cover letter],s("cover-letter"));field([AI use in cover letter],s("ai-cover"))}
      else if named and (has(s("cover-letter")) or has(s("ai-cover"))){[Cover letter information is supplied in the Cover letter export.];parbreak()}
    }
  }
}
