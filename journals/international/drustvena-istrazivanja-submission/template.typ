#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="hr"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Slika")
  let TB=T("Table","Tablica")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:12.5mm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):h=>text(weight:"bold")[#h.body. ]
  show heading.where(level:5):h=>text(weight:"bold",style:"italic")[#h.body. ]
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Prilog")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:15.6pt,entry-spacing:15.6pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw,other:false)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",if other{if local{[Keywords]}else{[Ključne riječi]}}else{T("Keywords","Ključne riječi")}): #kw]}
  }
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let part=meta.at("export_part",default:"main")
  if part=="response"{
    align(center,strong(T("Response to reviewers","Odgovor recenzentima")))
    align(center,meta.title)
    authors()
    s("cover-letter")
  }else{
    if not meta.is_blind{
      authors()
      if has(g("postal_address")){g("postal_address");parbreak()}
    }
    align(center,text(weight:"bold",upper(meta.title)))
    abstract(T("Abstract","Sažetak"),s("abstract"),meta.keywords_list.join(", "))
    abstract(if local{[Abstract]}else{[Sažetak]},s("abstract-other"),g("keywords_other"),other:true)
    field(T("Introduction","Uvod"),s("introduction"))
    oni-run-in-headings(s("body"))
    field(T("Conclusion","Zaključak"),s("conclusion"))
    if not meta.is_blind{
      field(T("Acknowledgements","Zahvale"),s("acknowledgements"))
      field(T("Funding","Financiranje"),s("funding"))
      field(T("Competing interests","Sukob interesa"),s("competing-interests"))
      field(T("Data availability","Dostupnost podataka"),s("data-availability"))
    }
    field(T("Ethical approval","Etičko odobrenje"),s("ethics-statement"))
    field(T("AI disclosure","Izjava o umjetnoj inteligenciji"),s("ai-declaration"))
    s("tables")
    s("figures")
    s("figure-legends")
    bib-section(T("References","Literatura"))
    appendix()
    if not meta.is_blind and has(s("cover-letter")){block(above:15.6pt,text(style:"italic",T("Export the response to reviewers separately.","Odgovor recenzentima izvezite zasebno.")))}
  }
}
