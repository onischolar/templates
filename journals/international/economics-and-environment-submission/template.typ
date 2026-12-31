#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:30mm,y:25mm))
  set text(font:("Cambria",)+latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.9pt,spacing:1.9pt,first-line-indent:(amount:10mm,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,above:19pt,below:13pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"regular")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.9pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  set table(align:left+top,stroke:.5pt,inset:4pt)
  show table:set text(size:9pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  set list(marker:([•],[-]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let sec(title,key)=if has(s(key)){heading(numbering:none,title);s(key)}
  let structured=(
    ("abstract-purpose","Purpose"),("abstract-methodology","Methodology/approach"),("abstract-findings","Findings"),
    ("abstract-limitations","Research limitations/implications"),("abstract-practical","Practical implications"),
    ("abstract-social","Social implications"),("abstract-originality","Originality/value")
  )
  {
    set par(justify:false,first-line-indent:0pt,leading:1.9pt,spacing:12pt)
    if au.len()>0{block(width:100%,sticky:true,au.map(a=>a.name).join(", "))}
    block(width:100%,sticky:true,text(size:18pt,upper(meta.title)))
    for a in au{
      block(above:10pt,below:10pt,[
        #a.name#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}#if has(a.at("affiliation",default:"")){[ – #a.affiliation]}
      ])
    }
    if named {
      if has(g("postal_address")){block(width:100%,[Correspondence address: #g("postal_address")])}
      for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
        block(width:100%,[e-mail: #a.email])
      }
    }
    if has(s("abstract")) or structured.any(x=>has(s(x.first()))){
      [ABSTRACT: #s("abstract")]
      for (k,label) in structured{if has(s(k)){parbreak();[#strong(label): #s(k)]}}
    }
    if meta.keywords_list.len()>0 {parbreak();[KEYWORDS: #meta.keywords_list.join(", ")]}
  }
  sec([Introduction],"introduction")
  s("body")
  sec([Conclusions],"conclusion")
  if named{sec([Acknowledgements],"acknowledgements")}
  if named and has(s("funding")) {sec([Funding],"funding")}
  sec([AI disclosure],"ai-declaration")
  if named {sec([The contribution of the authors],"author-contributions")}
  sec([Conflict of interest],"competing-interests")
  sec([Data availability],"data-availability")
  if has(g("title_pl")) or has(s("abstract-pl")) or has(g("keywords_pl")){
    set text(lang:"pl")
    set par(justify:false,first-line-indent:0pt,leading:1.9pt,spacing:13pt)
    if has(g("title_pl")) {block(width:100%,above:20pt,below:13pt,text(size:14pt,upper(g("title_pl"))))}
    if has(s("abstract-pl")) {[STRESZCZENIE: #s("abstract-pl")];parbreak()}
    if has(g("keywords_pl")) {[SŁOWA KLUCZOWE: #g("keywords_pl")]}
  }
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,[References])
    set text(size:10pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    s("bib_manual")
    let entries=slots.at("bib_entries",default:()).map(e=>if e.lang=="pl" {e+(body:[#e.body (in Polish).])}else{e})
    oni-bib-default(entries:entries,mode:"hanging",leading:2pt,entry-spacing:2pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1)).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    s("appendix")
  }
}
