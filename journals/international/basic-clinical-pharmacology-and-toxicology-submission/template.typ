#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  let kind=m("article_type",default:"original")
  let long-kind=kind in ("original","focused-review")
  let no-displays=kind in ("reflective","hot-topics")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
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
  
  show footnote.entry:e=>context if not query(<bcpt-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<bcpt-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<bcpt-parenthetical>).any(m=>m.value==e.note.location()) and (mode not in ("figures","tables") or not query(<bcpt-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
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
    field([Article type:],(original:"Original Article","focused-review":"Focused Review","short-communication":"Short Communication",letter:"Letter to the Editor",reflective:"Reflective Piece","hot-topics":"Hot Topics",editorial:"Editorial",obituary:"Obituary",announcement:"Announcement","policy-paper":"Policy Paper").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Correspondence address:],m("correspondence_address"))
    }
    field([Running title:],m("short_title"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    let title-disclosure=if has(safe("disclosure-statement")){safe("disclosure-statement")}else{conflict()}
    if has(title-disclosure){field([Disclosure Statement:],title-disclosure)}
  }
  let abstract()={
    if has(s("abstract")){
      if long-kind or mode=="complete"{part("abstract",[Abstract])}
      else{[This article type does not include an abstract. The complete manuscript retains it.];parbreak()}
    }
    if has(s("plain-language-summary")) or (long-kind and (has(s("abstract")) or has(s("body")))){
      if long-kind or mode=="complete"{heading(numbering:none,[Plain Language Summary]);s("plain-language-summary");parbreak()}
      else{[This article type does not include a plain language summary. The complete manuscript retains it.];parbreak()}
    }
  }
  let methods-etc()={
    for k in ("bcpt-policy-statement","natural-products-policy-statement","pharmacoepidemiology-policy-statement"){
      if has(s(k)){s(k);parbreak()}
    }
    field([Ethics approval:],safe("ethics"))
    field([Informed consent:],safe("consent"))
    field([Trial registration:],safe("trial-registration"))
    field([AI disclosure:],safe("ai-disclosure"))
  }
  let clean-body()={
    let parts=(("introduction",[Introduction and Background]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("methods","methods and materials")) or (p.first()=="introduction" and lower(number-text(x.body))=="introduction"))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let in-methods=false
    let method-done=false
    let methods-have=("bcpt-policy-statement","natural-products-policy-statement","pharmacoepidemiology-policy-statement").any(k=>has(s(k))) or ("ethics","consent","trial-registration","ai-disclosure").any(k=>has(safe(k)))
    let inline=kind in ("letter","editorial")
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head and not inline{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{
        if not method-done{methods-etc();method-done=true};in-methods=false
      }
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{
          if j==1 and methods-have and not method-done{
            if not inline{heading[Materials and Methods]};emit(j);methods-etc();method-done=true
          }else{emit(j,head:true)}
          done.push(j)
        }}
        if inline{[#x.body.];parbreak()}else{x}
        if i not in done{emit(i);done.push(i)}
        if i==1{in-methods=true}
      }else{if inline and x.func()==heading{[#x.body.];parbreak()}else{x}}
    }
    if in-methods and not method-done{methods-etc();method-done=true}
    for i in range(parts.len()){if i not in done{
      if i==1 and methods-have and not method-done{
        if not inline{heading[Materials and Methods]};emit(i);methods-etc();method-done=true
      }else{emit(i,head:true)}
    }}
    if methods-have and not method-done{methods-etc()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<bcpt-parenthetical>]);[ (#f.body)]}
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<bcpt-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if no-displays and mode=="main"{[is not accepted in this article type; the complete manuscript retains it.]}else if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<bcpt-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bcpt-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<bcpt-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("bcpt-note").update(0)
      {
        show footnote:f=>{counter("bcpt-note").step();context{let n=numbering("a",counter("bcpt-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<bcpt-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<bcpt-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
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
  let graphical()=if has(s("graphical-abstract")) or has(s("graphical-summary")){
    title()
    if named{authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    s("graphical-summary");parbreak()
    {show image:set image(width:50mm,height:60mm,fit:"contain");s("graphical-abstract")}
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="appendix"{title();appendices();refs()}
  else if mode=="supplement"{supp()}
  else if mode=="graphical"{graphical()}
  else if mode=="title"{details()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else{
    details()
    if has(s("body")) or has(s("abstract")) or has(s("plain-language-summary")){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("author-contributions"))){
      heading(numbering:none,[Acknowledgements]);s("acknowledgements");parbreak();field([Funding:],s("funding"));field([Author contributions:],s("author-contributions"))
    }else if not named{field([Funding:],safe("funding"))}
    if has(conflict()) or has(safe("disclosure-statement")){
      heading(numbering:none,[Conflict of Interest Statement])
      if has(safe("disclosure-statement")) and has(conflict()){conflict()}else{[See the Disclosure Statement on the title page.]}
      parbreak()
    }
    field([Data Availability Statement:],safe("data-availability"))
    field([Permission to reproduce:],safe("permission-to-reproduce"))
    capture({s("tables");s("figures")},markers:false)
    refs()
    if not no-displays or mode=="complete"{
      context if query(<bcpt-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false);s("figure-legends")}
      context if query(<bcpt-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    }else{
      context if query(<bcpt-art>).len()>0{[This article type does not accept figures or tables. The complete manuscript retains them.];parbreak()}
    }
    if mode=="complete"{
      context if query(<bcpt-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("appendix")){pagebreak(weak:true);appendices()}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")) or has(s("graphical-summary")){pagebreak(weak:true);graphical()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")){[Appendices are supplied separately.];parbreak()}
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("graphical-abstract")) or has(s("graphical-summary")){[The graphical abstract is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
