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
  let kind=m("article_type",default:"original")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:1):set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2):set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:3):set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<ijed-inline-note>).any(x=>x.value.loc==e.note.location()) and not query(<ijed-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<ijed-source-note>).any(x=>x.value==e.note.location()) and not query(<ijed-prose-note>).any(x=>x.value==e.note.location()){e}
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
  let declared(k,flag)=if has(safe(k)){safe(k)}else if named and m(flag,default:false){[None declared.]}else if not named{[Withheld for anonymous review.]}else{[Not provided.]}
  let lived-statement()=if has(safe("lived-experience")){safe("lived-experience")}else if named and m("no_lived_experience",default:false){[No specific efforts were undertaken to involve persons with lived experience in the study design or execution, or in the preparation of this manuscript.]}else if not named{[Withheld for anonymous review.]}else{[Not provided.]}
  let details()={
    set par(leading:5pt,spacing:3pt,first-line-indent:0pt)
    title();field([Article category:],(original:[Original Article],brief:[Brief Report],forum:[Forum],review:[Systematic Review],spotlight:[Spotlight]).at(kind));signatures()
    field([Word count:],m("word_count"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if named{field([Preprint link:],m("preprint_url"));field([Author contributions (CRediT):],s("author-contributions"))}
    field([Funding statement:],declared("funding","no_funding"))
    field([Conflict of interest:],declared("conflict-of-interest","no_conflict"))
    field([AI disclosure:],if has(safe("ai-disclosure")){safe("ai-disclosure")}else if not named{[Withheld for anonymous review.]}else{[Not provided.]})
    field([Lived-experience involvement:],lived-statement())
    if has(safe("data-availability")) or kind in ("original","brief"){field([Data, materials and code availability:],if has(safe("data-availability")){safe("data-availability")}else if named{[Not provided.]}else{[Withheld for anonymous review.]})}
    field([Permission to reproduce material:],safe("permissions"))
  }
  let prereg()={
    if named{field([Preregistration number:],m("preregistration_number"));field([Preregistration link:],m("preregistration_url"))}
    field([Preregistration:],safe("preregistration"))
  }
  let abstract()={
    let pairs=(("abstract-background",[Objective:]),("abstract-methods",[Method:]),("abstract-results",[Results:]),("abstract-discussion",[Discussion:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))) or has(safe("preregistration")) or (named and ("preregistration_number","preregistration_url").any(k=>has(m(k)))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{field(l,s(k));if k=="abstract-methods"{prereg()}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    heading(numbering:none,[Summary]);if has(s("summary")){s("summary");parbreak()}
  }
  let method-disclosures()={
    field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"));prereg()
    field([Lived-experience involvement:],safe("lived-experience"))
    field([Use of generative AI:],safe("ai-disclosure"))
    field([Last literature search:],m("search_date"))
  }
  let declarations()={
    if (named and has(s("acknowledgements"))) or has(safe("funding")){
      heading(numbering:none,[Acknowledgments]);if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      field([Funding:],safe("funding"))
    }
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
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ijed-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ijed-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijed-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<ijed-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ijed-note").update(0)
      {
        show footnote:f=>{counter("ijed-note").step();context{let n=counter("ijed-note").get().first();[#super(str(n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<ijed-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ijed-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(str(item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let noted-table(t,key)={
    let c=counter("ijed-inline-note-"+key)
    {
      show footnote:f=>{c.step();context{let n=c.get().first();[#super(str(n))#metadata((key:key,loc:f.location(),mark:n,body:f.body))<ijed-inline-note>]}}
      t
    }
    context {let notes=query(<ijed-inline-note>).filter(x=>x.value.key==key);if notes.len()>0{block(width:100%,{set par(leading:7pt,spacing:3pt);for note in notes{[#super(str(note.value.mark)) #note.value.body];parbreak()}})}}
  }
  let inline-layout(p,key:"default")=if p.kind==table{
    p.words;block(sticky:true,p.captions);noted-table(p.body,key)
    if p.note!=none{block(above:0.35em,p.note)};p.footnotes
  }else if p.kind==image{
    pdf.artifact([#metadata(true)<ijed-inline-image>])
    p.body;p.captions
    if p.note!=none{block(above:0.35em,p.note)};p.footnotes
  }else{oni-figure-layout(p)}
  let noted-doc(v,key)=if v!=none{
    show:oni-figures.with(layout:p=>inline-layout(p))
    show footnote:f=>context [ (#f.body)#metadata(f.location())<ijed-prose-note>]
    let method-found=false
    for (i,e) in v.at("children",default:(v,)).enumerate(){
      let segment=key+"-"+str(i)
      {
        {
          show figure.where(kind:table):f=>context{let p=oni-parts(f);pdf.artifact([#metadata((segment:segment,parts:p,body:f.body))<ijed-native-table>])}
          show table:t=>pdf.artifact([#metadata((segment:segment,parts:none,body:t))<ijed-native-table>])
          e
        }
        context for (j,item) in query(<ijed-native-table>).filter(x=>x.value.segment==segment).enumerate(){
          let v=item.value;let tk=segment+"-"+str(j)
          if v.parts==none{noted-table(v.body,tk)}else{inline-layout(v.parts,key:tk)}
        }
      }
      if key=="body" and not method-found and e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"){method-disclosures();method-found=true}
    }
    if key=="body" and not method-found{method-disclosures()}
  }
  let appendix()=if has(s("appendix")){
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
    appendix();noted-doc(s("supplementary"),"supplement");if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else{
    details();pagebreak(weak:true);abstract()
    noted-doc(oni-run-in-headings(s("body")),"body");noted-doc(s("tables"),"tables");noted-doc(s("figures"),"figures")
    if has(s("figure-legends")){part("figure-legends",[Additional figure legends])}
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named{part("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")) or has(s("supplementary")){[Supporting information and appendices are supplied separately.];parbreak()}
    }
  }
}
