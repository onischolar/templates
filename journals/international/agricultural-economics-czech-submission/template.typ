#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+left)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:14.7pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="Manuscript" and meta.at("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:19pt,below:8.7pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt)
  let table-note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==table-note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==table-note-number).len()}
    numbering("a",k)
  }
  let main-note-number(n)={
    let notes=query(footnote.entry).map(it=>it.note)
    let own=notes.position(it=>it.numbering==main-note-number and counter(footnote).at(it.location()).first()==n)
    let k=if own==none{n}else{notes.slice(0,own+1).filter(it=>it.numbering==main-note-number).len()}
    numbering("1",k)
  }
  set footnote(numbering:main-note-number)
  show table:set footnote(numbering:table-note-number)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let field(n,b)=if has(b){heading(numbering:none,n);b}
  let pair(n,b)=if has(b){[*#n:* #b];parbreak()}
  let headline()={
    pair([Manuscript type],g("article_type"))
    block(above:6pt,below:10pt,sticky:true,text(size:14pt,weight:"bold",meta.title))
  }
  let authors()=if au.len()>0{
    {
      for (i,a) in au.enumerate(){
        strong(a.name)
        let af=a.at("affiliation",default:"")
        if has(af) and affs.len()>1{super(str(affs.position(x=>x==af)+1))}
        if a.at("corresponding",default:false){"*"}
        if i < au.len()-1{[, ]}
      }
      parbreak()
    }
    for (i,af) in affs.enumerate(){
      [#if affs.len()>1{super(str(i+1))} #emph(af)]
      parbreak()
    }
    for a in au.filter(a=>a.at("corresponding",default:false)){
      let em=a.at("email",default:"")
      if has(em){pair([Corresponding author],em)}
    }
  }
  let author-table()=if au.len()>0{
    block(above:8pt,below:6pt,sticky:true,strong([Authors’ data]))
    let data=au.map(a=>{
      let words=a.name.split(" ")
      let surname=a.at("family_name",default:if words.len()>1{words.last()}else{a.name})
      let first=a.at("given_name",default:if words.len()>1{words.slice(0,-1).join(" ")}else{""})
      (first,surname,a.at("email",default:""),a.at("orcid",default:""))
    }).flatten()
    table(columns:(1fr,1fr,1.6fr,1.4fr),table.header([First name(s)],[Surname(s)],[E-mail],[ORCID]),..data)
    parbreak()
  }
  let capture(body)={
    show figure:f=>context{
      let p=oni-parts(f)
      if f.kind not in (image,table){f}
      else{
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let o=(kind:f.kind,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},n:n,numbering:f.numbering,supplement:f.supplement)
        pdf.artifact([#metadata(o)<agricecon-art>])
        block(above:6pt,below:6pt)[Insert #f.supplement #numbering(f.numbering,n) here.]
      }
    }
    show table:t=>{
      pdf.artifact([
        #metadata((kind:table,body:t,title:none,translated:none,n:none,numbering:none,note:none,supplement:[Table]))<agricecon-art>
        #block(above:6pt,below:6pt)[Insert this table here.]
      ])
    }
    body
  }
  let art-end()=context{
    let all=query(<agricecon-art>).map(x=>x.value)
    for o in all{
      pagebreak(weak:true)
      let cap=if o.n!=none{[#o.supplement #numbering(o.numbering,o.n). #if o.title!=none{o.title}]}
      if o.kind==table{
        set footnote(numbering:table-note-number)
        if cap!=none{block(width:100%,sticky:true,below:6pt,cap)}
        o.body
      }else{
        align(center,o.body)
        if cap!=none{block(width:100%,above:6pt,cap)}
      }
      if o.translated!=none{block(o.translated)}
      if o.note!=none{block(above:6pt,o.note)}
    }
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:19pt,below:8.7pt,upper([
      #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
    ]))
    s("appendix")
  }
  let bib-section()=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading([References])
    let manual=slots.at("bib_manual",default:none)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else if has(manual){manual}
  }
  if mode=="Title page"{
    headline()
    authors()
    author-table()
    pair([Abstract],s("abstract"))
    pair([Number of characters (including spaces)],g("character_count"))
    if named{
      pair([Acknowledgement],s("acknowledgements"))
      pair([Funding acknowledgement statement],s("funding"))
      pair([Author contributions],s("author-contributions"))
    }
    pair([Conflict of interest],s("competing-interests"))
  }else if mode=="Cover letter"{
    headline()
    authors()
    field([Accompanying letter],s("cover-letter"))
  }else if mode=="Supplement"{
    heading(numbering:none,[Supplementary file – for online publication only])
    set heading(numbering:"S1",supplement:[Supplementary material])
    set math.equation(numbering:"(S1)")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
    s("supplementary-material")
  }else{
    {
      set par(leading:15.6pt,spacing:15.6pt)
      headline()
      authors()
      pair([Abstract],s("abstract"))
      if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    }
    capture({
      field([Introduction],s("introduction"))
      s("body")
      field([Conclusion],s("conclusion"))
      appendices()
      s("figures")
      s("tables")
    })
    if named{
      field([Acknowledgement],s("acknowledgements"))
      field([Funding acknowledgement statement],s("funding"))
      field([Author contributions],s("author-contributions"))
      field([Author note],s("author-note"))
    }
    field([Conflict of interest],s("competing-interests"))
    field([Ethics],s("ethics-statement"))
    field([Data availability],s("data-availability"))
    field([Declaration of AI use],s("ai-declaration"))
    if has(s("supplementary-material")){block(above:6pt)[Supplementary material is available from Export part → Supplement for separate online publication.]}
    if named and has(s("cover-letter")){block(above:6pt)[The accompanying letter is available from Export part → Cover letter.]}
    bib-section()
    art-end()
    field([Figure legends],s("figure-legends"))
  }
}
