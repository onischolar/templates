#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"review-copy")
  let named=not meta.is_blind
  let article-type=g("article_type",d:"original")
  let short=article-type=="short"
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:30mm,numbering:none,header:context{
    if mode not in ("title","supplement","appendix","cover","figures","tables"){
      let starts=query(<pj-main-start>)
      if starts.len()>0{
        let n=here().page()-starts.first().location().page()+1
        if n>0{align(right,str(n))}
      }
    }else if mode!="title"{align(right,str(here().page()))}
  })
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context if not query(<aph-note>).any(m=>m.value.pos==e.note.location()) and not query(<aph-table-note>).any(m=>m.value.pos==e.note.location()){e}
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let flow(x)={if has(x){oni-run-in-headings(x)}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let titleline(t:title)={if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,strong(t)))}}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let ident()={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:12pt)
    for a in authors{
      block([#strong(a.name)#if has(a.at("present_address",default:"")){footnote(numbering:"*",[Present address: #a.present_address])}])
      for u in aff(a){block(u)}
      let fields=(a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")).filter(has)
      if fields.len()>0{block(fields.join("; "))}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if not authors.any(a=>a.at("corresponding",default:false)){
      let email-auth=authors.filter(a=>has(a.at("email",default:"")))
      if email-auth.len()>0{block([Corresponding author: #email-auth.first().name])}
    }
    if has(g("short_title")){block([Running title: #g("short_title")])}
    for (lab,v) in (("Postal address",g("correspondence_address")),("Telephone",g("correspondence_phone")),("Fax",g("correspondence_fax"))){if has(v){block([#lab: #v])}}
    sec("Contact details","contact-details")
    sec("Author note","author-note")
  }
  let declarations()={
    heading(numbering:none)[Disclosure of Conflict of Interest]
    let c=s(if named{"conflicts"}else{"conflicts-blind"})
    if has(c){flow(c)}
    else if g("conflict_status")=="none"{[The authors declare there are no conflicts of interest.]}
    parbreak()
    if named{
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgments]
        flow(s("acknowledgements"))
        flow(s("funding"))
        parbreak()
      }
      for (label,key) in (("Author contributions","author-contributions"),("Data availability","data-availability"),("Ethical approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("AI use disclosure","ai-declaration")){
        sec(label,key)
      }
    }else{sec("AI use disclosure","ai-declaration-blind")}
  }
  let abstract()={
    let fields=(("Purpose","abstract-introduction"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusion"))
    if has(s("abstract")) or fields.any(p=>has(s(p.last()))) or has(s("body")){
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        if article-type=="original"{
          for (lab,key) in fields{block([#strong[#lab:] #if has(s(key)){flow(s(key))}])}
          flow(s("abstract"))
        }else{
          flow(s("abstract"))
          for (lab,key) in fields{if has(s(key)){flow(s(key))}}
        }
      }
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let method-notes()={
    for (label,k) in (("Ethical approval","ethics-methods"),("Informed consent","consent-methods"),("Preregistration","preregistration")){
      let key=if named{k}else{k+"-blind"}
      if short and has(s(key)){block([#label: #s(key)])}
      else{sec(label,key)}
    }
  }
  let bodyflow()=if short{
    show heading:h=>text(weight:"regular",style:"normal",h.body + [. ])
    show heading:set align(left)
    show heading:set block(above:0pt,below:0pt)
    s("body")
  }else{flow(s("body"))}
  let capture(x,only:false)={
    show figure:f=>context{
      if f.kind in (table,image){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let orig=if p==none{f.body}else{p.body}
        let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:orig,title:caption,alt:f.at("alt",default:none),supplement:f.supplement,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<aph-art>])
        if not only and f.kind==image and mode!="review-copy"{block(emph[#f.supplement #n supplied separately.])}
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((raw:true,kind:table,body:t))<aph-art>])
    show footnote:f=>{
      counter("aph-note").step()
      context{
        let n=counter("aph-note").get().first()
        [#super(str(n))#metadata((n:n,body:f.body,pos:f.location()))<aph-note>]
      }
    }
    show footnote.entry:none
    if only{
      show selector(text).or(heading,math.equation,ref,raw,list,enum,parbreak,line,rect):none
      pdf.artifact(x)
    }else{flow(x)}
  }
  let notes()=context{
    let rows=query(<aph-note>)
    if rows.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      for row in rows{block(width:100%,[#super(str(row.value.n)) #row.value.body])}
      flow(s("notes"))
    }
  }
  let artwork(k,legends:false)=context{
    let rows=query(<aph-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and rows.len()>0{pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if legends{
        if r.title!=none{block(width:100%,above:6pt,[#if r.n!=none{strong([#r.supplement #r.n. ])}#r.title])}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
        continue
      }
      if mode not in ("figures","tables") or i>0{pagebreak(weak:true)}
      if k==table{
        counter("aph-table-note").update(0)
      }
      let draw()={
        if r.at("raw",default:false){r.body}
        else{
          figure(r.body,kind:k,supplement:r.supplement,numbering:if r.n==none{none}else{n=>r.n},caption:r.title,alt:r.alt)
          if r.translated!=none{block(r.translated)}
          if r.note!=none{block(r.note)}
          if r.footnotes!=none{r.footnotes}
        }
      }
      if k==table{
        show figure.where(kind:table):set block(breakable:true)
        show footnote:f=>{
          counter("aph-table-note").step()
          context{
            let n=numbering("a",counter("aph-table-note").get().first())
            [#super(n)#metadata((table-index:i,n:n,body:f.body,pos:f.location()))<aph-table-note>]
          }
        }
        draw()
      }else{draw()}
      if k==table{
        context for m in query(<aph-table-note>).filter(m=>m.value.table-index==i){
          block(width:100%,above:4pt,[#super(m.value.n) #m.value.body])
        }
      }
    }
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
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #letter.]}else{[]})
          if cuts.len()==0{heading(level:1)[Appendix]}
          flow(pieces.slice(start,end).join())
        }
      }
    }
  }
  if mode=="title"{set page(numbering:none);titleline();if named{ident()}}
  else if mode=="supplement"{titleline(t:[Supporting information]);titleline();flow(s("supplement"));refs()}
  else if mode=="appendix"{titleline();appendix();refs()}
  else if mode=="cover"{titleline(t:[Cover letter]);titleline();if named{ident();flow(s("cover-letter"))}}
  else if mode in ("figures","tables"){
    capture({s("body");s("tables");s("figures")},only:true)
    artwork(if mode=="tables"{table}else{image})
  }else{
    if named{
      titleline();ident()
      pagebreak(weak:true)
    }
    [#metadata(none)<pj-main-start>]
    titleline()
    if has(g("short_title")){block([Running title: #g("short_title")])}
    abstract()
    capture({bodyflow();s("tables");s("figures")})
    method-notes()
    notes()
    declarations()
    refs()
    artwork(table)
    if mode=="review-copy"{artwork(image)}else{artwork(image,legends:true)}
    sec("Figure legends","figure-legends")
    appendix()
    if mode=="review-copy"{
      sec("Supporting information","supplement")
      if named{sec("Cover letter","cover-letter")}
    }else if has(s("supplement")){block(emph[Supporting information supplied separately.])}
  }
}
