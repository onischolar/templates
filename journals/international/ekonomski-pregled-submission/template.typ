#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:8.7pt,spacing:8.7pt)
  let chapter-number(..nums) = [#numbering("1.1", ..nums.pos()).]
  set heading(numbering: chapter-number)
  show heading.where(level: 1, numbering: chapter-number): it => context {
    block(width: 100%, sticky: true, above: 15pt, below: 8.7pt, {
      set text(size: 12pt, weight: "bold")
      [#numbering(it.numbering, ..counter(heading).at(it.location())) #upper(it.body)]
    })
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:15pt,below:8.7pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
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
    let manual=slots.at("bib_manual",default:none)
    if has(manual){manual}
    let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.at("order",default:e.index))
    oni-bib-default(mode:"hanging",entries:entries.enumerate().map(pair=>{let (i,e)=pair;e+ (label:[#str(i+1).])}),leading:8.7pt,entry-spacing:8.7pt)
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
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Ključne riječi")): #kw]}
  }
  let capture(content)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let nr=if f.numbering==none{none}else{numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())}
        let title=if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,body:if p==none{f.body}else{p.body},title:title,number:nr,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated}))<ep-object>])
        block(above:6pt,below:6pt,[#if f.kind==image{F}else{TB} #nr. #title — #T("Insert here.","umetnite ovdje.")])
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,number:none,note:none,translated:none))<ep-object>#block(above:6pt,below:6pt)[#T("Unnumbered table — insert here.","Tablica bez broja — umetnite ovdje.")]])
    content
  }
  align(center,strong(meta.title))
  if not meta.is_blind{
    authors()
    for k in ("position","postal_address","telephone"){if has(g(k)){g(k);parbreak()}}
  }
  abstract(T("Abstract","Sažetak"),s("abstract"),meta.keywords_list.join(", "))
  if has(g("title_other")){align(center,strong(g("title_other")))}
  if has(s("abstract-other")){field(T("Sažetak","Abstract"),s("abstract-other"))}
  if has(g("keywords_other")){parbreak();[*#T("Ključne riječi","Keywords"):* #g("keywords_other")]}
  capture({
    if has(s("introduction")) { heading(level: 1, T("Introduction", "Uvod")); s("introduction") }
    s("body")
    if has(s("conclusion")) { heading(level: 1, T("Conclusions", "Zaključak")); s("conclusion") }
    if not meta.is_blind{
      field(T("Acknowledgements","Zahvale"),s("acknowledgements"))
      field(T("Funding","Financiranje"),s("funding"))
      field(T("Ethics","Etika"),s("ethics-statement"))
      field(T("Data availability","Dostupnost podataka"),s("data-availability"))
    }
    field(T("Conflict of interest","Sukob interesa"),s("competing-interests"))
    field(T("AI declaration","Izjava o AI"),s("ai-declaration"))
    appendix()
    s("tables");s("figures")
  })
  bib-section(T("References","Literatura"))
  context{
    for (i,p) in query(<ep-object>).map(x=>x.value).enumerate(){
      if i==0{pagebreak(weak:true)}else{v(8.7pt)}
      let title=if p.number==none{p.title}else{[#if p.kind==image{F}else{TB} #p.number. #p.title]}
      show figure.where(kind:table):set block(breakable:true)
      set figure.caption(position:top)
      figure(p.body,kind:p.kind,caption:title,numbering:none,supplement:[],outlined:false)
      if p.translated!=none{p.translated}
      if p.note!=none{block(above:3pt,text(size:10pt,p.note))}
    }
  }
  s("figure-legends")
}
