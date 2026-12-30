#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:12pt) if g("line_numbers",d:false) and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):it=>block(above:6pt,below:3pt,emph(it.body))
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let letter-table-note = true
  show footnote.entry: e => context {
    if not query(<sn-table-note>).any(m => m.value.loc == e.note.location()) { e }
  }
    let table-body(body) = context {
      let start = here()
      counter("sn-table-note").update(0)
      {
        show footnote: f => {
          counter("sn-table-note").step()
          context {
            let mark = numbering("a", counter("sn-table-note").get().first())
            [#super(mark)#metadata((loc:f.location(), mark:mark, body:f.body))<sn-table-note>]
          }
        }
        body
      }
      context {
        let notes = query(selector(<sn-table-note>).after(start).before(here()))
        for m in notes { block(width:100%, above:4pt, text(size:8pt)[#super(m.value.mark) #m.value.body]) }
        if notes.len()>0 { counter(footnote).update(n=>calc.max(0,n - notes.len())) }
      }
    }
  show: oni-figures.with(layout: p => if p.kind == table {
      p.words
      if p.above { p.captions; v(5pt, weak:true) }
      table-body(p.body)
      if not p.above { v(5pt, weak:true); p.captions }
      if p.note != none { block(width:100%, above:4pt, p.note) }
      p.footnotes
    } else { oni-figure-layout(p) })
  set figure(gap:6pt)
  show figure:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:it=>context{block(width:100%,[#strong[#it.supplement #it.counter.display(it.numbering)] #it.body])}
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let part(k,title,allow:true)=if allow and has(s(k)){
    heading(numbering:none,title)
    s(k);parbreak()
  }
  let safe(k,title)=part(if named{k}else{k+"-blind"},title)
  let title()=if has(meta.title){block(width:100%,below:15pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let people()=if named{
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,authors.map(a=>[
        #a.name#let ids=units(a).map(u=>str(orgs.position(v=>v==u)+1))
        #if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}
      ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("orcid","ORCID"),("present_address","Present address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
      if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block([† These authors contributed equally to this work.])}
    }
    if has(s("author-note")){s("author-note");parbreak()}
  }
  let front()={
    title()
    people()
    if named{part("title-note",[Title note]);part("acknowledgements",[Acknowledgements]);part("author-contributions",[Author contributions])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    part("supplementary-information",[Supplemental Information])
  }
  if mode=="title-page"{front();return}
  if mode=="cover-letter"{title();if named{people();part("cover-letter",[Cover letter])};return}
  if mode=="supplement"{title();people();supplement();refs();return}
  front()
  part("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Key Words:* #meta.keywords_list.join("; ")])}
  s("body")
  s("tables");s("figures")
  part("figure-legends",[Figure legends])
  if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  heading(numbering:none)[Statements and Declarations]
  if named{
    part("funding",[Funding])
  }
  if not has(s(if named{"data-availability"}else{"data-availability-blind"})){heading(level:2,numbering:none)[Data availability]}else{safe("data-availability",[Data availability])}
  safe("materials-availability",[Materials availability])
  safe("code-availability",[Code availability])
  safe("consent-participation",[Consent to participate])
  safe("ethics-approval",[Ethics approval])
  safe("consent",[Consent for publication])
  if not has(s(if named{"competing-interests"}else{"competing-interests-blind"})){heading(level:2,numbering:none)[Competing interests]}else{safe("competing-interests",[Competing interests])}
  part("abbreviations",[Abbreviations])
  part("supplementary-note",[Supplemental Information])
  refs()
  if mode=="complete"{
    if has(s("supplementary-information")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary-information")){block(width:100%,above:8pt,[Supplemental Information is supplied separately.])}
    if named and has(s("cover-letter")){block(width:100%,above:8pt,[The cover letter is supplied separately.])}
  }
}
