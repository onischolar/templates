#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<medadv-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<medadv-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<medadv-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show:oni-figures
  let field(label,v)=if has(v){parbreak();[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The authors declare no conflicts of interest.]}
  let details()={
    title()
    field([Article type:],(research:"Original Article",review:"Review",concise:"Short Communication",case:"Case Report",commentary:"Commentary",editorial:"Editorial",letter:"Letter to the Editor",correspondence:"Correspondence",perspective:"Perspective",guideline:"Clinical Guidelines").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address: #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"))
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
    if named{part("acknowledgements",[Acknowledgments]);field([CRediT:],s("credit"));field([Author contributions:],s("author-contributions"))}
    field([Funding:],safe("funding"))
    field([Conflict of interest statement:],conflict())
    field([Data availability statement:],safe("data-availability"))
    field([Ethics approval:],safe("ethics"))
    field([Patient consent:],safe("consent"))
    field([Permissions:],safe("permission-to-reproduce"))
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let ab=has(s("abstract")) or parts.any(p=>has(s(p.first())))
    let allowed=kind in ("research","review","concise","guideline")
    if (ab or has(safe("trial-registration"))) and (allowed or mode=="complete"){
      heading(numbering:none)[Abstract]
      if kind=="research"{
        if has(s("abstract")) or has(s("abstract-background")){field([Background:],{s("abstract");if has(s("abstract")) and has(s("abstract-background")){parbreak()};s("abstract-background")})}
        for (k,l) in parts.slice(1){field([#l:],s(k))}
      }else{
        s("abstract")
        for (k,l) in parts{if has(s(k)){s(k);parbreak()}}
      }
      field([Trial registration:],safe("trial-registration"))
    }else if ab{[This article type excludes an abstract. It remains in the complete manuscript.];parbreak()}
    if not allowed and mode!="complete"{field([Trial registration:],safe("trial-registration"))}
    if meta.keywords_list.len()>0{
      if kind in ("research","review","concise","case","guideline") or mode=="complete"{field([Keywords:],meta.keywords_list.join(", "))}
      else{[Keywords are excluded for this article type and retained in the complete manuscript.];parbreak()}
    }
    part("practitioner-points",[Practitioner Points])
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("background",[Background]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{let i=idx(x);if i!=none{for j in range(i){if j not in explicit and j not in done{emit(j,head:true);done.push(j)}};x;if i not in done{emit(i);done.push(i)}}else{x}}
    for i in range(parts.len()){if i not in done{emit(i,head:true)}}
    field([AI disclosure:],safe("ai-disclosure"))
    part("abbreviations",[List of abbreviations])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<medadv-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #[is supplied separately.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<medadv-art> #if not only and markers{[Unnumbered table is supplied separately.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<medadv-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<medadv-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("medadv-note").update(0)
      {
        show footnote:f=>{counter("medadv-note").step();context{let idx=counter("medadv-note").get().first()-1;let n=range(calc.floor(idx/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(idx,4))).join();[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<medadv-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<medadv-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    s("appendix")
  }
  let supp()={
    title()
    part("supplementary",[Supporting Information])
    if mode=="supplement"{refs()}
  }
  let graphical()=if has(s("graphical-summary")) or has(s("graphical-abstract")){
    title()
    if named{authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    s("graphical-summary");parbreak()
    {show image:set image(width:50mm,height:60mm,fit:"contain");s("graphical-abstract")}
  }
  let inline-body(doc)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let title=if p!=none{p.title}else if f.caption!=none{f.caption.body}else{none}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,title:title,translated:if p!=none{p.translated}else{none},note:if p!=none{p.note}else{none}))<medadv-inline-legend>])
      f
    }
    doc
  }
  if mode=="graphical"{graphical()}
  else if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="appendix"{title();appendices();refs()}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else{
    details()
    if has(s("body")) or has(s("abstract")) or ("methods","results","discussion","introduction").any(k=>has(s(k))){pagebreak(weak:true)}
    counter(footnote).update(0)
    abstract()
    if mode=="revision"{
      capture({clean-body();s("tables");s("figures")})
      refs()
      context if query(<medadv-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")}
    }else{
      inline-body({clean-body();s("tables");s("figures")})
      refs()
      context if query(<medadv-inline-legend>).len()>0 or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none,[Figure legends])
        for el in query(<medadv-inline-legend>){
          let v=el.value
          if v.title!=none{block(width:100%,[*Figure #v.n.* #v.title]);if v.translated!=none{v.translated};if v.note!=none{v.note}}
        }
        s("figure-legends")
      }
    }
    if mode=="complete"{
      if has(s("appendix")){pagebreak(weak:true);appendices()}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-summary")) or has(s("graphical-abstract")){pagebreak(weak:true);graphical()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")){[Appendices are supplied separately.];parbreak()}
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("graphical-summary")) or has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
