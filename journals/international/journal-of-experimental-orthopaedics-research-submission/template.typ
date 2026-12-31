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
  let kind=m("article_type",default:"original")
  let lead=4pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:8pt,below:4pt,sticky:true)
  set table(inset:(x:4pt,y:3pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){n=>text(size:7pt,str(n))}else{none},numbering-scope:"document")
  show footnote.entry:set par.line(numbering:none)
  set footnote(numbering:"1")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<jeo-inline-note>).any(x=>x.value.loc==e.note.location()) and not query(<jeo-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jeo-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let altline(body,caption)={
    let vals=image-alt(body).filter(a=>a not in (none,"") and a!=alt-plain(caption)).dedup()
    block(width:100%,[*Alt text:* #if vals.len()>0{vals.join("; ")}else{[Not supplied.]}])
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:8pt,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""));field([Present address (#a.name):],a.at("present_address",default:""))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author:],a.name)}
      field([Correspondence address:],m("correspondence_address"))
    }
  }
  let declared(k)=if has(safe(k)){safe(k)}else if named{[Not provided.]}else{[Withheld for anonymous review.]}
  let abstract()={
    let pairs=(("abstract-purpose",[Purpose:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in pairs{if kind=="narrative-review"{if has(s(k)){s(k);parbreak()}}else{field(l,s(k))}}
    }
    if has(safe("trial-registration")) or has(m("trial_registration_date")){field([Trial registration:],[#safe("trial-registration") #m("trial_registration_date")])}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    field([Level of evidence:],s("level-of-evidence"))
  }
  let details()={
    set par.line(numbering:none)
    title();signatures();field([Article type:],(original:[Original research],systematic-review:[Systematic review],narrative-review:[Narrative review]).at(kind));field([Word count:],m("word_count"));abstract()
    if named{part("acknowledgements",[Acknowledgments]);part("author-contributions",[Author contributions])}
    part("abbreviations",[Abbreviations])
    heading(numbering:none,[Statements and declarations])
    field([Funding:],declared("funding"));field([Competing interests:],declared("conflict-of-interest"))
    for (k,l) in (("ethics",[Ethics approval:]),("consent",[Consent:]),("trial-registration",[Trial registration:]),("permissions",[Permission to reproduce materials:]),("data-availability",[Data availability:])){field(l,safe(k))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let method-disclosures()={field([Use of AI:],safe("ai-disclosure"))}
  let body()={
    let doc=s("body")
    let entries=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let key(h)=if h.func()==heading and h.depth==1{let x=lower(number-text(h.body));if x=="introduction"{"introduction"}else if x.contains("method"){"methods"}else if x=="results"{"results"}else if x=="discussion"{"discussion"}else if x in ("conclusion","conclusions"){"conclusions"}else{none}}else{none}
    let seen=()
    for e in nodes{
      let k=key(e)
      if k!=none{for (j,l) in entries{if j==k{break};if j not in seen and not nodes.any(x=>key(x)==j) and (has(s(j)) or j=="methods" and ("ai-disclosure",).any(x=>has(safe(x)))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures()};seen.push(j)}}}
      e
      if k!=none and k not in seen{s(k);if k=="methods"{method-disclosures()};seen.push(k)}
    }
    for (j,l) in entries{if j not in seen and (has(s(j)) or j=="methods" and ("ai-disclosure",).any(x=>has(safe(x)))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures()}}}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jeo-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jeo-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jeo-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jeo-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jeo-note").update(0)
      {
        show footnote:f=>{counter("jeo-note").step();context{let n=counter("jeo-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:numbering("a",n),body:f.body))<jeo-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jeo-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        altline(p.body,p.title)
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let noted-table(t,key)={
    let c=counter("jeo-inline-note-"+key)
    {
      show footnote:f=>{c.step();context{let n=c.get().first();[#super(numbering("a",n))#metadata((key:key,loc:f.location(),mark:numbering("a",n),body:f.body))<jeo-inline-note>]}}
      t
    }
    context {let notes=query(<jeo-inline-note>).filter(x=>x.value.key==key);if notes.len()>0{block(width:100%,{set par(leading:7pt,spacing:3pt);for note in notes{[#super(note.value.mark) #note.value.body];parbreak()}})}}
  }
  let inline-layout(p,key:"default")=if p.kind==table{
    p.words;block(sticky:true,p.captions);noted-table(p.body,key)
    if p.note!=none{block(above:0.35em,p.note)};p.footnotes
  }else if p.kind==image{
    pdf.artifact([#metadata(true)<jeo-inline-image>])
    p.body
    if p.title!=none{block([#if p.number!=none{strong(p.number)} #p.title])};altline(p.body,p.title)
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(above:0.35em,p.note)};p.footnotes
  }else{oni-figure-layout(p)}
  let noted-doc(v,key)=if v!=none{
    show:oni-figures.with(layout:p=>inline-layout(p))
    for (i,e) in v.at("children",default:(v,)).enumerate(){
      let segment=key+"-"+str(i)
      {
        {
          show figure.where(kind:table):f=>context{let p=oni-parts(f);pdf.artifact([#metadata((segment:segment,parts:p,body:f.body))<jeo-native-table>])}
          show table:t=>pdf.artifact([#metadata((segment:segment,parts:none,body:t))<jeo-native-table>])
          e
        }
        context for (j,item) in query(<jeo-native-table>).filter(x=>x.value.segment==segment).enumerate(){
          let v=item.value;let tk=segment+"-"+str(j)
          if v.parts==none{noted-table(v.body,tk)}else{inline-layout(v.parts,key:tk)}
        }
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    noted-doc(a,"appendix")
  }
  let supp()={
    title();block([Journal of Experimental Orthopaedics]);signatures()
    heading(numbering:none,[Supporting information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    noted-doc(s("supplementary"),"supplement")
    if mode=="supplement"{refs()}
  }
  let graphical()={
    title();signatures(details:false)
    field([Graphical abstract summary:],s("graphical-summary"))
    {set figure(numbering:none);s("graphical-abstract")}
  }
  if mode=="title"{details()}
  else if mode=="figures"{capture({body();s("tables");s("figures");s("appendix")},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="figure-legends"{capture({body();s("tables");s("figures");s("appendix")},only:true);replay(image);s("figure-legends")}
  else if mode=="tables"{capture({body();s("tables");s("figures");s("appendix")},only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="graphical-summary"{title();signatures(details:false);field([Graphical abstract summary:],s("graphical-summary"))}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  else{
    if mode=="complete"{details();pagebreak(weak:true)}
    title();if mode=="main" and named{signatures(details:false)}
    abstract()
    noted-doc(body(),"body");noted-doc(s("tables"),"tables");noted-doc(s("figures"),"figures")
    if has(s("figure-legends")){part("figure-legends",[Additional figure legends])}
    if mode=="main"{if has(safe("data-availability")){field([Data availability:],safe("data-availability"))};if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("conflict-of-interest"))){[Author information and declarations are supplied on the separate title page.];parbreak()}}
    appendix()
    if ("ethics","consent","conflict-of-interest","funding").any(k=>has(safe(k))){
      heading(numbering:none,[Declarations])
      for (k,l) in (("ethics",[Ethics approval:]),("consent",[Informed consent:]),("conflict-of-interest",[Competing interests:]),("funding",[Funding:])){field(l,safe(k))}
    }
    refs()
    if has(s("supplementary")){if mode=="complete"{pagebreak(weak:true);supp()}else{[Supporting information is supplied separately.];parbreak()}}
    if has(s("graphical-abstract")) or has(s("graphical-summary")){if mode=="complete"{pagebreak(weak:true);graphical()}else{[Graphical abstract is supplied separately.];parbreak()}}
    if mode=="complete" and named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}
  }
}
