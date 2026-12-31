#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_mode")
  let authors=if named{meta.authors}else{()}
  let lead=8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if mode in ("main","complete","title-page"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:e=>context if not query(<inline-note>).any(m=>m.value==e.note.location()){e}
  set heading(numbering:"1.1.")
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show heading.where(level:5):set text(size:10pt,style:"italic",weight:"regular")
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:5pt)
  show figure: set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let field(l,v,required:false)=if required or has(v){heading(numbering:none,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let equal-statements=("equal":[These authors contributed equally to this work.],"first":[These authors share first authorship.],"senior":[These authors share senior authorship.],"last":[These authors share last authorship.],"equal-first":[These authors contributed equally to this work and share first authorship.],"equal-senior":[These authors contributed equally to this work and share senior authorship.],"equal-last":[These authors contributed equally to this work and share last authorship.])
  let title()={if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}}
  let front()={
    title()
    if named{
      if authors.len()>0{
        authors.map(a=>[#if a.at("equal_contribution",default:false){super("‡")}#a.name#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("present_address",default:"")){h(0.15em);footnote([Present address: #a.at("present_address",default:"")])}]).join([, ])
        if has(g("group_author")){[, #g("group_author")]}
        parbreak()
      }else{pair([Collaborative author group],g("group_author"))}
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      if authors.any(a=>a.at("equal_contribution",default:false)){[#super("‡") #equal-statements.at(g("equal_statement"),default:equal-statements.equal)];parbreak()}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{corr=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in corr{pair([Corresponding Author],[#a.name#if has(a.at("email",default:"")){[ (#a.email)]}]);pair([Work address],a.at("address",default:""))}
      pair([Work address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
    }
    pair([Running Title],g("running_title"))
    pair([Keywords],meta.keywords_list.join(", "))
    field([Abbreviations],s("abbreviations"))
  }
  let abstracts()={
    field([Non-Specialist Summary],s("non-specialist-summary"))
    let parts=((("abstract-background",),[INTRODUCTION]),(("abstract-objective",),[OBJECTIVES]),(("abstract-methods",),[METHODS]),(("abstract-results",),[RESULTS]),(("abstract-conclusions",),[CONCLUSION]))
    if has(s("abstract")) or parts.any(x=>x.first().any(k=>has(s(k)))){
      heading(numbering:none,[Abstract])
      s("abstract");parbreak()
      for (ks,l) in parts{pair(l,ks.map(s).filter(has).join([ ]))}
    }
  }
  let generic(label,field-key,status,confirmed)={
    let v=priv(field-key)
    field(label,if has(v){v}else if g(status)=="none"{confirmed},required:true)
  }
  let disclosures()={
    if named{field([Acknowledgements],s("acknowledgements"))}
    generic([Artificial Intelligence Use],"ai-declaration","ai_status",[None.])
    generic([Competing Interests],"competing-interests","conflict_status",[The authors declare that the research was conducted in the absence of any financial, commercial, or other relationships that could be construed as a potential competing interest.])
    if named{field([CRediT Author Statement],s("author-contributions"),required:true)}
    field([Data/Code Availability Statement],priv("data-availability"))
    field([Ethics Statement],if has(priv("ethics")){priv("ethics")}else if g("ethics_status")=="no-human"{[This study did not involve the use of any human patient samples or specimens.]},required:true)
    generic([Funding Support],"funding","funding_status",[This research received no financial or in-kind support from public, commercial, or not-for-profit sectors.])
    if has(priv("funder-role")) or g("influence_status")=="none"{field([Funding Influence],if has(priv("funder-role")){priv("funder-role")}else{[Funding Support had no influence on any aspect of this work or its publication.]})}
    if named{field(if has(g("group_author")){text(g("group_author"))}else{[Group Members]},s("group-members"))}
  }
  let sections()={
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-note>]);[ (#f.body)]}
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion],[Conclusion])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods])) or (l==[Conclusion] and e.body==[Conclusions]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and has(priv("ethics-methods"))){
      heading(level:1,labels.at(i))
      s(keys.at(i));parbreak()
      if i==1{priv("ethics-methods");parbreak()}
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(x=>x==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e;s(keys.at(i));parbreak()
        if i==1{priv("ethics-methods");parbreak()}
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
    s("tables")
    s("figures")
    if has(s("appendix")){
      set heading(numbering:"A.1.")
      counter(heading).update(0)
      s("appendix")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let supplement()={
    set par.line(numbering:none)
    heading(numbering:none,[Supplementary Material])
    title()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    s("supplementary");parbreak()
    field([Supplementary Captions],s("supplementary-caption"))
  }
  if mode=="title-page"{front()}
  else if mode=="supplement"{supplement();refs()}
  else if mode=="cover-letter"{if named{s("cover-letter")}}
  else{
    front()
    abstracts()
    sections()
    disclosures()
    refs()
    if has(s("supplementary")) or has(s("supplementary-caption")){
      if mode=="complete"{pagebreak(weak:true);supplement()}else{[Supplementary material is supplied separately. Choose Export file → Supplementary material.];parbreak()}
    }
    if named and has(s("cover-letter")){
      if mode=="complete"{field([Revision Cover Letter],s("cover-letter"))}else{[The revision cover letter is supplied separately. Choose Export file → Revision cover letter.];parbreak()}
    }
  }
}
