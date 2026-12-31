#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"original")
  let short=kind in ("research-letter","nutshell","response")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","body-only","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(style:"italic")
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));contacts=e.slice(0,calc.min(1,e.len()))}
  let line-field(label,v,required:false)=if has(v) or required{[#label #v];parbreak()}
  let field(label,v,required:false)=if has(v) or required{block(width:100%,[*#label* #v])}
  let title()=if has(meta.title){block(width:100%,below:lead+4pt,sticky:true,strong(meta.title))}
  let byline()=if named and authors.len()>0{
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in contacts{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
  }
  let conflict()=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){[No conflicts of interest declared.]}
  let title-page()={
    set text(size:12pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
    set par.line(numbering:none)
    if has(meta.title){meta.title;parbreak()}
    if named{
      let degrees=m("author_degrees").split(";")
      let names=authors.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}])
      line-field([Author name(s):],names.join([, ]))
      if orgs.len()>0{line-field([Author affiliation(s):],orgs.enumerate().map(((i,u))=>[#super(str(i+1)) #u]).join([; ]))}
      for a in contacts{line-field([Corresponding Author:],a.name);line-field([Corresponding author email address:],a.at("email",default:""));line-field([ORCID:],a.at("orcid",default:""))}
      for a in authors{if a not in contacts and has(a.at("email",default:"")){line-field([#a.name — email:],a.email)};if has(a.at("present_address",default:"")){line-field([#a.name — present address:],a.present_address)}}
    }
    v(12pt)
    for (k,label) in (("word_count",[Word Count:]),("abstract_word_count",[Abstract word count:]),("figure_count",[Figures:]),("table_count",[Tables:]),("supp_figure_count",[Supplementary Figures:]),("supp_table_count",[Supplementary Tables:])){line-field(label,m(k))}
    v(12pt)
    line-field([Running title:],m("short_title"))
    if meta.keywords_list.len()>0{line-field([Key words:],meta.keywords_list.join(", "))}
    if named{line-field([Acknowledgements:],s("acknowledgements"))}
    line-field([Conflict of interest:],conflict(),required:named)
    line-field([Data availability:],safe("data-availability"),required:named)
    if named{line-field([Author Contribution(s):],s("author-contributions"));line-field([Funding Information:],s("funding"))}
  }
  let abs()=if has(s("abstract")){
    if not short or mode=="complete"{heading[Summary];s("abstract");parbreak()}
    else{[An abstract is not part of this article type; view the complete review copy to read it.];parbreak()}
  }
  let body-flow()={
    let defs=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{defs.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body))=="methods"))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let emit(i,head:false)=if has(s(defs.at(i).first())){if head{heading(defs.at(i).last())};s(defs.at(i).first());parbreak()}
    for x in nodes{let i=idx(x);if i!=none{for j in range(i){if j not in explicit and j not in done{emit(j,head:true);done.push(j)}};x;if i not in done{emit(i);done.push(i)}}else{x}}
    for i in range(defs.len()){if i not in done{emit(i,head:true)}}
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){heading[References];if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let appendix()=if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);s("appendix")}
  let support()=if has(s("supporting-information")){title();heading[Supporting Information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supporting-information")}
  let social()=if has(s("social-summary")) or has(m("social_handles")){title();if named{for a in contacts{field([Corresponding author:],a.name)}};heading[Social media summary];s("social-summary");if named{field([X handles:],m("social_handles"))}}
  let visual()=if has(s("visual-abstract")){title();if named{for a in contacts{field([Corresponding author:],a.name)}};heading[Visual abstract];s("visual-abstract")}
  let declarations()={
    field([Ethics approval:],safe("ethics"))
    field([Patient consent:],safe("consent"))
    field([Permission to reproduce material:],safe("permission-to-reproduce"))
    field([Clinical trial registration:],safe("trial-registration"))
    if mode=="body-only" or not named{
      if named{heading[Acknowledgements];s("acknowledgements");field([Funding:],s("funding"));field([Authorship statement:],s("author-contributions"))}
      field([Conflict of interest:],conflict(),required:true)
      field([Data availability:],safe("data-availability"))
    }
  }
  if mode=="title"{set page(paper:"us-letter",margin:(left:40pt,right:40pt,top:30pt,bottom:40pt),numbering:none);title-page()}
  else if mode=="supporting"{support();bib()}
  else if mode=="social"{social()}
  else if mode=="visual"{visual()}
  else if mode=="cover"{title();byline();if named{s("cover-letter")}}
  else{
    if named and mode!="body-only"{
      set page(paper:"us-letter",margin:(left:40pt,right:40pt,top:30pt,bottom:40pt),numbering:none)
      title-page()
      if has(s("body")) or has(s("abstract")) or ("introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
      set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
    }else{title();if named{byline()}}
    abs()
    if kind=="response"{[To the Editor];parbreak()}
    if kind=="nutshell"{[In a Nutshell];parbreak()}
    if kind=="research-letter"{show heading:h=>[ #h.body: ];body-flow()}else{body-flow()}
    s("figures");s("tables")
    declarations()
    appendix()
    bib()
    if mode=="complete"{
      if has(s("supporting-information")){pagebreak(weak:true);support()}
      if has(s("social-summary")){pagebreak(weak:true);social()}
      if has(s("visual-abstract")){pagebreak(weak:true);visual()}
      if named and has(s("cover-letter")){heading[Cover letter];s("cover-letter")}
    }else{
      if has(s("supporting-information")){[Supporting information is supplied separately.];parbreak()}
      if has(s("social-summary")){[The social media summary is supplied separately.];parbreak()}
      if has(s("visual-abstract")){[The visual abstract is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
