#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt

  set document(title:meta.title,author:authors.map(a=>a.name))
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",default:true) and mode=="main"
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:(x:5pt,y:7.8pt),align:left+top)
  show heading:set block(above:lead,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<aur-body-note>).any(m=>m.value==e.note.location()) and not query(<aur-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<aur-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}

  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if details and has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}
    }
  }
  let correspondence()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    if c.len()>0 or has(m("correspondence_address")){
      heading(numbering:none,[Correspondence to])
      for a in c{field([Name:],a.name);field([Email:],a.at("email",default:""))}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"))
    }
  }
  let disclosures()={
    if has(safe("conflict-of-interest")){field([Conflict of interest:],safe("conflict-of-interest"))}
    else if named and m("no_conflict",default:false){field([Conflict of interest:],[None declared.])}
  }
  let details()={
    title();signatures();correspondence()
    field([Running title:],m("short_title"))
    if named{
      field([Funding statement:],s("funding"))
      field([Conflicts of interest:],s("conflict-of-interest"))
      field([Data availability statement:],s("data-availability"))
      field([Ethics approval statement:],s("ethics"))
      field([Patient consent statement:],s("consent"))
      field([Permission to reproduce material:],s("permission"))
      field([Clinical trial registration:],s("trial-registration"))
    }
  }
  let end-declarations()={
    if (named and (has(s("acknowledgements")) or has(s("author-contributions")))) or has(safe("funding")){
      heading(numbering:none)[Acknowledgements]
      if named{if has(s("acknowledgements")){s("acknowledgements");parbreak()};field([Author contributions:],s("author-contributions"))}
      field([Funding:],safe("funding"))
    }
    heading(numbering:none)[Conflict of Interest Statement]
    if has(safe("conflict-of-interest")){safe("conflict-of-interest");parbreak()}
    else if named and m("no_conflict",default:false){[None declared.];parbreak()}
    if not named{part("data-availability-blind",[Data availability statement])}
  }
  let abstract()={
    heading(numbering:none)[Summary]
    if has(s("abstract")){s("abstract");parbreak()}
    for (k,label) in (("abstract-introduction",[Introduction:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusion",[Conclusions:])){field(label,s(k))}
    field([Clinical trial registration:],safe("trial-registration"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.sorted().join("; "))}
    heading(numbering:none)[Impacts]
    if has(s("impacts")){block(width:100%,stroke:.5pt,inset:8pt,s("impacts"));parbreak()}
  }
  let method-disclosures()={
    field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Use of AI:],safe("ai-disclosure"))
  }
  let clean-body()={
    let doc=s("body");let found=false
    let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
    let real-method=parts.any(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let extra=has(safe("ethics")) or has(safe("consent")) or has(safe("ai-disclosure"))
    for e in parts{
      if not real-method and not found and extra and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion"){
        heading(numbering:none,[Methods]);method-disclosures();found=true
      }
      e
      if not found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();found=true}
    }
    if not found and extra{heading(numbering:none,[Methods]);method-disclosures()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<aur-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<aur-art> #if not only and markers{[#if mode in ("complete","main"){[Unnumbered table appears after References.]}else{[An unnumbered table is supplied separately.]}]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<aur-source-note>])}
      doc
    }else{
      doc
    }
  }
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alts).flatten()+alts(c.at("body",default:none))}
  let altline(body,title)={let v=alts(body).filter(a=>a not in (none,"") and a!=plain(title)).dedup();block(width:100%,[*Alt text:* #if v.len()>0{v.join("; ")}else{[Not supplied.]}])}
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<aur-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("aur-note").update(0)
      {
        show footnote:f=>{counter("aur-note").step();context{let i-note=counter("aur-note").get().first();let sym=("†","‡","§","¶").at(calc.rem(i-note - 1,4));let n=sym * (calc.floor((i-note - 1)/4)+1);[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<aur-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<aur-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)};altline(p.body,p.title)
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false)
    heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]));let a=s("appendix");if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])};a};s("supplementary");part("supporting-caption",[Supporting Information legends]);part("supplementary-readme",[README]);part("supplementary-references",[Supplementary references])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true,art-only:false)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="title"{details()}
  else if mode=="cover"{
    title()
    if named{s("cover-letter");parbreak();disclosures()}
  }
  else if mode=="supplement"{supp()}
  else{
    {set par.line(numbering:none);details()}
    abstract()
    capture(clean-body())
    end-declarations()
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<aur-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends]);replay(image);s("figure-legends")
    }
    context if query(<aur-art>).any(m=>m.value.kind==table){pagebreak(weak:true);set par.line(numbering:none);replay(table)}
    if mode=="complete"{context if query(<aur-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")) or has(s("supplementary-readme")) or has(s("supplementary-references"))){parbreak();[Appendices and supporting information are supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supporting-caption")) or has(s("supplementary-readme")) or has(s("supplementary-references")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter]);disclosures()}
    }
  }
}
