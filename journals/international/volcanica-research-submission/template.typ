#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  let main=mode in ("main","complete")
  let line-numbers=m("line_numbers",d:true) and main
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:.7in,y:1in),header:context{
    set text(font:latin-sans,size:9pt)
    if counter(page).get().first()==1{align(center,[#m("cover_note",d:"Research article") for review])}
    else{grid(columns:(1fr,auto),if named{m("short_title")}else{""},[Volcanica])}
  },footer:context{align(right,text(font:latin-sans,size:9pt,[Page #counter(page).display()]))})
  let body-font=("Antykwa Poltawskiego",..latin-serif)
  let heading-font=("Roboto Condensed",..latin-sans)
  set text(font:body-font,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:4pt,justify:true,first-line-indent:1em)
  set par.line(numbering:if line-numbers{n=>if calc.rem(n,5)==0{str(n)}else{""}}else{none},number-align:left,number-clearance:6pt)
  show table:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(font:heading-font,size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:4pt)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:1):smallcaps
  show heading.where(level:3):set text(style:"italic")
  set figure.caption(separator:[: ])
  show figure.caption:set text(font:heading-font,size:10pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"*")
  let field(k,label,private:false)=if (not private or named) and has(s(k)){heading(numbering:none,label);s(k)}
  let declared(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k)}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(unit).flatten().dedup()
  let title()=align(center,text(font:heading-font,size:17pt,meta.title))
  let identities()=if named and authors.len()>0{
    set text(font:heading-font,size:12pt)
    set par(first-line-indent:0pt,justify:false)
    authors.map(a=>[#a.name#if unit(a).len()>0{super(unit(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]).join([, ]);parbreak()
    set text(size:10pt)
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{if has(a.at("email",default:"")){[*Correspondence:* #a.name, #a.email];parbreak()}}
  }
  let abs()={
    set text(font:heading-font)
    set par(first-line-indent:0pt)
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if has(s("second-language-abstract")){heading(numbering:none,if has(m("abstract_language")){m("abstract_language")}else{[Second-language abstract]});s("second-language-abstract");parbreak()}
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let identity-notes()={
    field("author-contributions",[Author contributions],private:true)
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none,[Acknowledgements])
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding")}
    }
  }
  let notes()={
    identity-notes()
    declared("conflict-of-interest",[Conflicts of interest])
    declared("data-availability",[Data availability])
    declared("ai-language",[AI-assisted editing or translation])
  }
  let body()={
    let v=s("body")
    let p=if has(v){v.at("children",default:(v,))}else{()}
    let i=p.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methods and materials","methodology"))
    let stop=if i==none{p.len()}else{let n=p.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{p.len()}else{i+1+n}}
    let extra()=if has(safe("ai-research")){if i==none{heading(numbering:none,[Methods])};heading(level:2,numbering:none,[Use of AI in research]);safe("ai-research")}
    for (n,e) in p.enumerate(){if n==stop{extra()};e}
    if stop==p.len(){extra()}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    a
  }
  let supplements()=if has(s("supplementary")){
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  if mode=="title-page"{title();identities();if named{identity-notes()}}
  else if mode=="summary"{title();field("nontechnical-summary",[Non-technical summary])}
  else if mode=="supplement"{title();supplements();refs()}
  else{
    title();identities();abs();body();notes();refs();appendix()
    if mode=="complete"{if has(s("supplementary")){pagebreak(weak:true);supplements()};if has(s("nontechnical-summary")){pagebreak(weak:true);field("nontechnical-summary",[Non-technical summary])}}
    else{if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}}
  }
}
