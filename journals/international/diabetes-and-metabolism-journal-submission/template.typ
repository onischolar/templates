#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { (("consent", meta.at("anonymous_consent", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(if meta.is_blind and k=="ai-declaration" {"ai-declaration-blind"} else {k},default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let part=m("document_part",default:"Complete manuscript")
  set footnote.entry(separator:none) if part=="Separate figures"
  let blind=m("is_blind",default:false) or part in ("Graphical abstract", "Highlights","Separate figures","Supplementary material")
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(m("title")){m("title")}else{none},author:authors.map(a=>a.at("name",default:"")))
  set page(paper:m("paper_size",default:"a4"),margin:3cm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:image):set figure(alt:"Figure in separate artwork file.") if part=="Blinded main manuscript"
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry: f=>context{
    if not query(<dmj-table-note>).any(item=>item.value.loc==f.note.location()) and not query(<source-note>).any(m=>m.value==f.note.location()){f}
  }
  show: oni-figures.with(layout:parts=>{
    if parts.kind==table{
      parts.words
      if parts.above{parts.captions;v(8pt,weak:true)}
      counter("dmj-table-note").update(0)
      context{
        let start=here()
        {
          show footnote:f=>{
            counter("dmj-table-note").step()
            context{
              let mark=numbering("a",counter("dmj-table-note").get().first())
              [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body)) <dmj-table-note>]
            }
          }
          parts.body
        }
        if not parts.above{v(8pt,weak:true);parts.captions}
        if parts.note!=none{block(width:100%,above:4pt,align(left,parts.note))}
        context{
          let items=query(selector(<dmj-table-note>).after(start).before(here()))
          if items.len()>0{
            block(width:100%,above:4pt,align(left,items.map(item=>[#super(item.value.mark) #item.value.body]).join([; ])))
          }
        }
      }
    }else{oni-figure-layout(parts)}
  })
  let bib()={
    let b=s("bibliography")
    let manual=s("bib_manual")
    if has(b) or has(manual){
      heading(numbering:none,[REFERENCES])
      if has(b){render-bib(b,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{manual}
    }
  }
  let figure-notice(f)=context block(width:100%,above:6pt,below:6pt,align(left,[
    Insert #f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} here. See Figure Legends.
    Select Separate figures in Document part or upload the original artwork.
  ]))
  let art-record(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
    let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let body=if p==none{f.body}else{p.body}
    pdf.artifact([#metadata((body:body,n:n,title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<art-file>])
  }
  let appendix()=if has(s("appendix")){
      if part!="Separate figures"{pagebreak(weak:true)}
      let a=s("appendix")
      let children=a.fields().at("children",default:(a,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
      for c in (counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      set heading(numbering:"A.1",supplement:[Appendix])
      show figure:set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
      show heading.where(level:1):h=>{
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        h
      }
      show figure.where(kind:image):f=>if part=="Separate figures"{art-record(f)}else if part=="Blinded main manuscript"{figure-notice(f)}else{f}
      a
    }
  if part in ("Complete manuscript","Title page") or (part=="Blinded main manuscript" and not blind){
    if has(m("title")){block(strong(m("title")))}
    if not blind{
      if has(m("running_title")){block([Running title: #m("running_title")])}
      if authors.len()>0{
        block(above:27.6pt,below:27.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      if has(s("equal-contribution")){s("equal-contribution")}
      if contacts.len()>0 or has(m("correspondence_address")){
        block(above:27.6pt,sticky:true,strong([Corresponding author:]))
        for a in contacts{block([#a.at("name",default:"")#if has(m("correspondence_degree")){[, #m("correspondence_degree")]}])}
        if has(m("correspondence_address")){block(m("correspondence_address"))}
        if has(m("correspondence_phone")){block([Telephone: #m("correspondence_phone")])}
        for a in contacts{if has(a.at("email",default:"")){block([E-mail: #a.email])}}
      }
      let os=authors.filter(a=>has(a.at("orcid",default:"")))
      if os.len()>0{
        block(sticky:true,strong([ORCID iDs]))
        for a in os{block([#a.at("name",default:""): #a.orcid])}
      }
      for (k,label) in (("conflict-of-interest","CONFLICTS OF INTEREST"),("author-contributions","AUTHOR CONTRIBUTIONS"),("funding","FUNDING"),("acknowledgements","ACKNOWLEDGMENTS")){
        if has(s(k)){heading(numbering:none,label);s(k)}
      }
    }
  }
  if part in ("Complete manuscript","Blinded main manuscript"){
    let aks=("abstract-background","abstract-methods","abstract-results","abstract-conclusion")
    let als=("Background","Methods","Results","Conclusion")
    let abs=has(s("abstract")) or aks.any(k=>has(s(k)))
    let kw=(m("keywords_list",default:())+m("keywords_en_list",default:())).dedup()
    let needs-abstract=m("article_type",default:"Original Article") not in ("Editorial","Letter to the Editor")
    if (part=="Complete manuscript" or (part=="Blinded main manuscript" and not blind)) and (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
    if part=="Blinded main manuscript" and blind and has(m("title")){block(strong(m("title")))}
    set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt) if m("line_numbers",default:false)
    show table:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    if (abs or kw.len()>0) and (needs-abstract or part=="Complete manuscript"){
      if abs{
        heading(numbering:none,[ABSTRACT])
        if has(s("abstract")){s("abstract")}
        for (i,k) in aks.enumerate(){if has(s(k)){block([#strong(als.at(i)+":") #s(k)])}}
      }
      if has(m("clinical_trial_registration")){block([Clinical trial registration: #m("clinical_trial_registration")])}
      if kw.len()>0{block([#strong([Keywords:]) #kw.join("; ")])}
    }else if abs or kw.len()>0{
      block(width:100%,[This article category does not require an abstract or keywords. Review the complete manuscript or incorporate the text into the body.])
    }
    if has(s("body")){
      if (abs or kw.len()>0) and (needs-abstract or part=="Complete manuscript"){pagebreak(weak:true)}
      set par(spacing:15.6pt)
      show heading.where(level:1):set block(above:27.6pt)
      show heading.where(level:1):it=>{show text:upper;it}
      show heading.where(level:2):set block(above:15.6pt)
      show heading.where(level:3):set block(above:29.4pt)
      show figure.where(kind:image): f=>if part=="Blinded main manuscript"{figure-notice(f)}else{f}
      s("body")
    }
    for (k,label) in (("consent","Consent"),("data-availability","Data availability"),("ai-declaration","AI disclosure")){
      if has(s(k)){heading(numbering:none,label);s(k)}
    }
    for (k,label) in (("ethics-statement","Ethics statement"),("declaration","Declaration")){if not blind and has(s(k)){heading(numbering:none,label);s(k)}}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    if has(s("tables")){
      pagebreak(weak:true)
      show figure.where(kind:table):it=>{pagebreak(weak:true);it}
      s("tables")
    }
    context{
      let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none and f.supplement!=[Supplementary Fig.])
      if fs.len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        block(sticky:true,strong([Figure Legends]))
        for f in fs{
          let p=oni-parts(f)
          let n=numbering(f.numbering,..f.counter.at(f.location()))
          block(width:100%,[#f.supplement #n. #if p==none{f.caption.body}else{p.title}])
          if p!=none{p.translated;p.note;p.footnotes}
        }
        s("figure-legends")
      }
    }
    if has(s("figures")){
      pagebreak(weak:true)
      if part=="Complete manuscript"{s("figures")}else{show figure.where(kind:image): f=>figure-notice(f);s("figures")}
    }
    appendix()
    if has(s("supplementary")){
      if part=="Complete manuscript"{
        pagebreak(weak:true)
        heading(numbering:none,[Supplementary data])
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"1")
        show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
        s("supplementary")
      }else{block(width:100%,[Supplementary data are supplied separately. Select Supplementary material in Document part.])}
    }
    if part=="Blinded main manuscript"{
      if has(s("graphical-abstract")){block(width:100%,[Select Graphical abstract in Document part to export the supplied graphical abstract.])}
      if has(s("highlights")){block(width:100%,[Select Highlights in Document part to export the supplied highlights.])}
    }
  }
  if part=="Separate figures"{
    set page(numbering:none)
    {
      show figure:f=>if f.kind==image{art-record(f)}
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(table).or(math.equation):none
      show selector(list).or(enum).or(parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact({s("body");s("tables");s("figures");appendix()})
    }
    context{
      for (i,p) in query(<art-file>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,p.body)
        block(width:100%,above:6pt,[Fig. #p.n. #p.title])
        if p.translated!=none{p.translated;parbreak()}
        if p.note!=none{p.note;parbreak()}
        p.footnotes
      }
    }
  }
  if part=="Supplementary material"{
    if has(m("title")){block(strong(m("title")))}
    if has(s("supplementary")){
      heading(numbering:none,[Supplementary data])
      show figure.where(kind:image):set figure(supplement:[Supplementary Fig.],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"1")
      s("supplementary")
      bib()
    }
  }
  if part=="Graphical abstract"{
    set page(numbering:none)
    show figure.where(kind:image):f=>f.body
    s("graphical-abstract")
  }
  if part=="Highlights"{
    if has(s("highlights")){heading(numbering:none,[Highlights]);s("highlights");bib()}
  }
  if part=="Complete manuscript"{
    if has(s("graphical-abstract")){
      pagebreak(weak:true)
      heading(numbering:none,[Graphical abstract])
      {show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}
    }
    if has(s("highlights")){pagebreak(weak:true);heading(numbering:none,[Highlights]);s("highlights")}
  }
}
