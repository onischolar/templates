#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    if not has(rt){
      let short=""
      for w in str(title).split(" "){
        let candidate=if short==""{w}else{short+" "+w}
        if candidate.len()>50{break}
        short=candidate
      }
      rt=short
    }
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading: set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set figure(gap:10pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:top)
  show figure.caption: c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true): oni-raw-block
  let flow(x)={if has(x){oni-run-in-headings(x,levels:(4,5))}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let first-title()={if has(title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(title)))}}
  let titlepage()={
    v(48pt)
    first-title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      if authors.len()>0{
        block(width:100%,align(center,authors.map(x=>[#x.name#if units.len()>1{super(aff(x).map(u=>str(units.position(y=>y==u)+1)).join(","))}]).join([, ])))
        for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(str(i+1))} #u]))}
      }
      if authors.len()>0 or ("author-note","funding","conflicts","acknowledgements","prior-dissemination","preregistration","related-studies","data-availability").any(k=>has(s(k))){
        heading(numbering:none)[Author Note]
        flow(s("author-note"))
        for x in authors{
          let details=(("Postal address",x.at("address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")),("Present address",x.at("present_address",default:"")))
          if details.any(z=>has(z.last())) or x.at("corresponding",default:false){
            block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
          }
        }
        if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
        for (label,key) in (("Funding","funding"),("Conflicts of interest","conflicts"),("Prior dissemination","prior-dissemination"),("Preregistration","preregistration"),("Related studies","related-studies"),("Data availability","data-availability"),("Acknowledgments","acknowledgements")){
          if has(s(key)){block([#strong[#label:] #s(key)])}
        }
      }
    }
  }
  let abstract()={
    let fields=(("Objective","abstract-objective"),("Method","abstract-method"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    if has(s("abstract")) or fields.any(p=>has(s(p.at(1)))){
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        for (label,key) in fields{
          if has(s(key)){block([#strong[#label:] #s(key)])}
        }
        flow(s("abstract"))
      }
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(s("clinical-impact")) or has(s("body")){
      heading(numbering:none)[Clinical impact statement]
      flow(s("clinical-impact"))
    }
  }
  let method-notes()={
    let key(k)=if named{k}else{k+"-blind"}
    for (label,k) in (("Ethics approval","ethics"),("Informed consent","consent-participate"),("Data availability","data-availability"),("AI use disclosure","ai-declaration")){
      if (k!="data-availability" or not named) and has(s(key(k))){heading(level:2,numbering:none,label);flow(s(key(k)))}
    }
  }
  let bodyflow()={
    let b=s("body")
    if has(b){
      let p=if b.has("children"){b.children}else{(b,)}
      let mi=p.position(x=>x.func()==heading and x.body in ([Method],[Methods],[METHOD],[METHODS],[Materials and Methods],[Materials and methods]))
      let end=if mi==none{p.len()}else{range(mi+1,p.len()).find(j=>p.at(j).func()==heading and p.at(j).at("depth",default:1)==1)}
      let at=if end==none{p.len()}else{end}
      flow(p.slice(0,at).join())
      method-notes()
      flow(p.slice(at).join())
    }else{method-notes()}
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let appendix()={
    if has(s("appendix")){
      pagebreak(weak:true)
      let b=s("appendix")
      let p=if b.has("children"){b.children}else{(b,)}
      let cuts=range(p.len()).filter(i=>p.at(i).func()==heading and p.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=cuts.at(i+1,default:p.len())
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #letter]}else{[]})
          if cuts.len()==0{heading(level:1)[Appendix]}
          flow(p.slice(start,end).join())
        }
      }
    }
  }
  let overlap()={
    if has(s("data-overlap-masked")){
      pagebreak(weak:true)
      let a=s("appendix")
      let parts=if has(a){if a.has("children"){a.children}else{(a,)}}else{()}
      let n=if has(a){calc.max(1,parts.filter(x=>x.func()==heading and x.at("depth",default:1)==1).len())+1}else{1}
      let letter=numbering("A",n)
      heading(numbering:none)[Appendix #letter: Masked data overlap]
      counter(figure.where(kind:table)).update(0)
      set figure(numbering:i=>[#letter#i])
      flow(s("data-overlap-masked"))
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="supplement"{first-title();sec("Supplementary material","supplement");refs()}
  else if mode=="cover"{
    if named{
      heading(numbering:none)[Cover letter]
      first-title()
      for a in authors{
        if a.at("corresponding",default:false) or has(a.at("email",default:"")){block([#a.name#if has(a.at("email",default:"")){[ — #a.email]}])}
      }
      block([Peer-review preference: #if g("review_preference",d:"masked")=="masked"{[Masked]}else{[Unmasked]}])
      flow(s("cover-letter"))
      sec("Related studies from the same data set","cover-related-studies")
    }
  }
  else{
    titlepage()
    if has(s("abstract")) or has(s("body")) or meta.keywords_list.len()>0{
      pagebreak(weak:true)
      abstract()
    }
    if has(s("body")){
      pagebreak(weak:true)
      first-title()
    }
    bodyflow()
    refs()
    sec("Tables","tables")
    sec("Figures","figures")
    appendix()
    if mode=="complete"{
      sec("Supplementary material","supplement")
      if named{sec("Cover letter","cover-letter");sec("Related studies from the same data set","cover-related-studies")}
    }
    overlap()
  }
}
