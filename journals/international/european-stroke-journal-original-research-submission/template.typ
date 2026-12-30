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
  let mode=m("document_mode",default:"complete")
  let lead=15.6pt
  let kind=m("article_type",default:"research")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show ref:r=>context{let e=r.element;if kind=="research" and e!=none and e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","patients and methods"){link(e.location(),[Patients and Methods])}else{r}}
  show heading.where(level:1):e=>if kind=="research" and lower(number-text(e.body)) in ("methods","materials and methods","methodology","patients and methods"){block(sticky:true,strong([Patients and Methods]))}else{e}
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<esj-inline-note>).any(x=>x.value.loc==e.note.location()) and not query(<esj-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<esj-source-note>).any(x=>x.value==e.note.location()){e}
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
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}#if details and has(a.at("present_address",default:"")){footnote(numbering:"a",[Present address (#a.name): #a.present_address])}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name)}
      for a in authors{field([Email (#a.name):],a.at("email",default:""))}
      field([Address:],m("correspondence_address"))
    }
  }
  let declared(k,flag)=if has(safe(k)){safe(k)}else if m(flag,default:false){[None declared.]}else if not named{[Withheld for anonymous review.]}else{[Not provided.]}
  let details()={
    set par(leading:5pt,spacing:3pt,first-line-indent:0pt)
    title();field([Article type:],(research:[Original research],review:[Review article],protocol:[Protocol]).at(kind));signatures()
    if named{
      field([Author degrees:],m("author_degrees"));field([Corresponding author degree:],m("correspondence_degree"))
      field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
      field([Dual lead authors:],m("dual_lead"));field([Dual senior authors:],m("dual_senior"))
    }
    field([Word count:],m("word_count"))
    context {
      let items=query(<esj-art>).map(x=>x.value)
      let tc=query(<esj-native-table>).len()
      let fc=query(<esj-inline-image>).len()
      if items.len()>0 or tc+fc>0{field([Number of tables and figures:],[#(if items.len()>0{items.filter(v=>v.kind==table).len()}else{tc}) tables; #(if items.len()>0{items.filter(v=>v.kind==image).len()}else{fc}) figures])}
    }
    if has(safe("ethics")){field([Ethical approval statement:],safe("ethics"))}
    if has(safe("consent")){field([Patient consent statement:],safe("consent"))}
    if has(safe("trial-registration")){field([Clinical trial registration:],safe("trial-registration"))}
    if has(safe("permissions")){field([Permission to reproduce material:],safe("permissions"))}
    if named{field([Acknowledgements:],s("acknowledgements"))}
    field([Conflicts of interest:],declared("conflict-of-interest","no_conflict"))
    field([Funding:],declared("funding","no_funding"))
  }
  let abstract()={
    let pairs=if kind=="protocol"{(("abstract-background",[Background:]),("abstract-study-design",[Study design:]),("abstract-study-endpoints",[Study endpoints:]),("abstract-summary",[Summary:]),("abstract-trial-registration",[Trial registration:]))}
      else if kind=="review"{(("abstract-introduction",[Purpose:]),("abstract-methods",[Method:]),("abstract-results",[Findings:]),("abstract-discussion",[Discussion:]),("abstract-conclusions",[Conclusion:]))}
      else{(("abstract-introduction",[Introduction:]),("abstract-methods",[Patients and methods:]),("abstract-results",[Results:]),("abstract-discussion",[Discussion:]),("abstract-conclusions",[Conclusion:]))}
    let all=("abstract-introduction","abstract-methods","abstract-results","abstract-discussion","abstract-conclusions","abstract-background","abstract-study-design","abstract-study-endpoints","abstract-summary","abstract-trial-registration")
    if has(s("abstract")) or all.any(k=>has(if k=="abstract-trial-registration"{safe(k)}else{s(k)})) or (kind=="protocol" and (has(safe("trial-registration")) or has(safe("abstract-trial-registration")))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{if k=="abstract-trial-registration"{if has(safe(k)){field(l,safe(k))}else{field(l,safe("trial-registration"))}}else{field(l,s(k))}}
      for k in all.filter(k=>not pairs.any(p=>p.first()==k)){let v=if k=="abstract-trial-registration"{safe(k)}else{s(k)};if has(v){v;parbreak()}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declarations()={
    heading(numbering:none,[Acknowledgements]);if named{if has(s("acknowledgements")){s("acknowledgements")}else{[Not provided.]}}else{[Withheld for anonymous review.]};parbreak()
    heading(numbering:none,[Author contributions]);if named{if has(s("author-contributions")){s("author-contributions")}else{[Not provided.]}}else{[Withheld for anonymous review.]};parbreak()
    heading(numbering:none,[Conflicts of interest]);declared("conflict-of-interest","no_conflict");parbreak()
    heading(numbering:none,[Funding]);declared("funding","no_funding");parbreak()
    if kind!="review" or has(safe("data-availability")){
      heading(numbering:none,[Data availability]);if has(safe("data-availability")){safe("data-availability")}else if named{[Not provided.]}else{[Withheld for anonymous review.]};parbreak()
    }
    if has(safe("ai-disclosure")){heading(numbering:none,[AI disclosure]);safe("ai-disclosure");parbreak()}
  }
  let clean-body()={s("body");s("tables");s("figures")}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<esj-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<esj-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<esj-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<esj-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("esj-note").update(0)
      {
        show footnote:f=>{counter("esj-note").step();context{let n=counter("esj-note").get().first();[#super(str(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<esj-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<esj-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(str(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let noted-table(t,key)={
    let c=counter("esj-inline-note-"+key)
    {
      show footnote:f=>{c.step();context{let n=c.get().first();[#super(str(n))#metadata((key:key,loc:f.location(),mark:n,body:f.body))<esj-inline-note>]}}
      t
    }
    context for note in query(<esj-inline-note>).filter(x=>x.value.key==key){block(width:100%,[#super(str(note.value.mark)) #note.value.body])}
  }
  let inline-layout(p,key:"default")=if p.kind==table{
    p.words;block(sticky:true,p.captions);noted-table(p.body,key)
    if p.note!=none{block(above:0.35em,p.note)};p.footnotes
  }else if p.kind==image{
    pdf.artifact([#metadata(true)<esj-inline-image>])
    p.body;p.captions
    let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
    block(width:100%,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])
    if p.note!=none{block(above:0.35em,p.note)};p.footnotes
  }else{oni-figure-layout(p)}
  let noted-doc(v,key)=if v!=none{
    show:oni-figures.with(layout:p=>inline-layout(p))
    for (i,e) in v.at("children",default:(v,)).enumerate(){
      let segment=key+"-"+str(i)
      {
        {
          show figure.where(kind:table):f=>context{let p=oni-parts(f);pdf.artifact([#metadata((segment:segment,parts:p,body:f.body))<esj-native-table>])}
          show table:t=>pdf.artifact([#metadata((segment:segment,parts:none,body:t))<esj-native-table>])
          e
        }
        context for (j,item) in query(<esj-native-table>).filter(x=>x.value.segment==segment).enumerate(){
          let v=item.value;let tk=segment+"-"+str(j)
          if v.parts==none{noted-table(v.body,tk)}else{inline-layout(v.parts,key:tk)}
        }
      }
    }
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let doc=s("appendix");let nodes=doc.at("children",default:(doc,))
    counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1")
    show heading.where(level:1):e=>context block(sticky:true,strong([Appendix #counter(heading).display("A")#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(level:1,[Appendix])}
    noted-doc(doc,"appendix")
  }
  let supp()={
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supplementary");if mode=="supplement"{refs()}
  }
  let visual-preview()={
    heading(numbering:none,[Visual abstract preview]);title();set figure(numbering:none);s("graphical-abstract")
  }
  if mode=="author-details"{capture(clean-body(),only:true);counter(footnote).update(0);details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="visual-preview"{visual-preview()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else{
    details();pagebreak(weak:true);abstract()
    noted-doc(s("body"),"body");noted-doc(s("tables"),"tables");noted-doc(s("figures"),"figures")
    if has(s("figure-legends")){part("figure-legends",[Additional figure legends])}
    declarations();appendix()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);visual-preview()}
      if named{part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Visual abstract is supplied separately.];parbreak()}
    }
  }
}
