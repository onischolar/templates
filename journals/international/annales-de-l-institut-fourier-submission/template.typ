#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let fr=meta.at("lang",default:"en-US").starts-with("fr")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let m(k)=meta.at(k,default:"")
  let words(a)=a.at("affiliation_list",default:()).map(u=>if fr{u.name}else{if has(u.at("name_en",default:"")){u.name_en}else{u.name}}).filter(has)
  let short=if has(m("running_title")){m("running_title")}else{meta.title}
  let who=if named and has(m("running_authors")){m("running_authors")}else{short}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:158mm,height:240mm,margin:(x:21.9mm,y:29.3mm),header-ascent:18pt,footer-descent:36pt,
    header:context{
      if here().page()>1{
        set text(size:7.97pt)
        let even=calc.even(here().page())
        grid(columns:(auto,1fr,auto),align:(left,center,right),
          if even{counter(page).display()}else{[]},if even{who}else{short},if even{[]}else{counter(page).display()})
      }
    })
  set text(font:latin-serif.slice(4),size:9.96pt,lang:if fr{"fr"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:10pt,all:false),leading:2.99pt,spacing:2.99pt)
  set heading(numbering:"1.1.")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set align(center)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:27pt,below:14pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set text(weight:"bold",size:9.96pt)
  show heading.where(level:1):set text(size:10.91pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:3):set block(above:18pt,below:14pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>smallcaps([#h.body. ])
  set footnote(numbering:"(1)")
  show footnote.entry:set text(size:7.97pt)
  set table(align:left+top,inset:3pt)
  show table:set text(size:7.97pt)
  show table.cell:set par(first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.caption:set text(size:8.97pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set figure.caption(separator:[. — ])
  let unlabeled-k=if fr{"Mots-clés"}else{"Keywords"}
  let classification=if fr{"Classification math."}else{"Math. classification"}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  v(52pt)
  block(width:100%,above:0pt,below:15pt,sticky:true,align(center,text(size:11.96pt,weight:"bold",meta.title)))
  if named and authors.len()>0{
    block(width:100%,below:18pt,align(center,strong(authors.map(a=>a.name).join(", ",last:if fr{" et "}else{" and "}))))
  }
  if has(m("title_alt")){block(width:100%,below:6pt,align(center,text(size:9.96pt,m("title_alt"))))}
  if meta.keywords_list.len()>0 or has(m("msc")) or has(m("keywords_alt")) or (named and (has(s("funding")) or has(s("acknowledgements")))){
    footnote(numbering:n=>"")[
      #set text(size:7.97pt)
      #if meta.keywords_list.len()>0{[#emph(unlabeled-k): #meta.keywords_list.join(", ").];parbreak()}
      #if has(m("keywords_alt")){[#emph(if fr{"Keywords"}else{"Mots-clés"}): #m("keywords_alt").];parbreak()}
      #if has(m("msc")){[#emph(classification): #m("msc").];parbreak()}
      #if named and has(s("funding")){[#text("(*)") #s("funding")];parbreak()}
      #if named and has(s("acknowledgements")){s("acknowledgements")}
    ]
  }
  counter(footnote).update(0)
  block(width:100%,inset:(x:10pt),above:10pt,below:16pt,{
    set text(size:7.97pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("abstract")){[#smallcaps(if fr{"Résumé"}else{"Abstract"}). — #s("abstract")];parbreak()}
    if has(s("abstract-alt")){[#smallcaps(if fr{"Abstract"}else{"Résumé"}). — #s("abstract-alt")]}
  })
  oni-run-in-headings(s("body"),levels:(4,5))
  s("figures");s("tables")
  part("notes",if fr{"Notes complémentaires"}else{"Additional notes"})
  let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
  part(ai,if fr{"Déclaration d’utilisation de l’IA"}else{"AI use disclosure"})
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    oni-run-in-headings(s("appendix"),levels:(4,5))
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    {show heading:set text(weight:"regular",size:9.96pt);heading(numbering:none)[#if fr{"BIBLIOGRAPHIE"}else{"BIBLIOGRAPHY"}]}
    if has(s("bibliography")){render-bib(s("bibliography"),size:7.97pt,leading:2pt,entry-spacing:3pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  if named{
    block(width:100%,above:12pt,inset:(left:45mm),{
      set text(size:7.97pt);set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      for a in authors{
        block(width:100%,above:5pt,sticky:true,a.name)
        for v in words(a){block(v)}
        for k in ("department","address","location","present_address"){if has(a.at(k,default:"")){block(a.at(k))}}
        if has(a.at("email",default:"")){block(link("mailto:"+a.email,a.email))}
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
    })
  }
  part("figure-legends",if fr{"Légendes des figures"}else{"Figure legends"})
  part("table-legends",if fr{"Légendes des tableaux"}else{"Table legends"})
  part("supplementary-caption",if fr{"Légendes du supplément"}else{"Supplementary captions"})
  part("supplement",if fr{"Matériel supplémentaire"}else{"Supplementary material"})
}
