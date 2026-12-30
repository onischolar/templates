#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let fr=manuscript-lang=="fr"
  let tr(en,french)=if fr{french}else{en}
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mode=g("document_part",d:"manuscript")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:210mm,height:260mm,margin:(inside:35mm,outside:30mm,top:25mm,bottom:28mm),header-ascent:10pt,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      pdf.artifact(text(size:8.4pt,if calc.odd(n){[#upper(r) #h(1fr) #n]}else{[#n #h(1fr) #r]}))
    }
  })
  set text(font:("BaskervilleF",)+latin-serif,size:11.5pt,lang:if fr{"fr"}else{"en"},region:if fr{"FR"}else{"US"},top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:2.2pt,first-line-indent:(amount:11mm,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:10.9pt)
  show heading:set block(above:12pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic",size:11.5pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:11.5pt)
  set math.equation(numbering:"(1)",number-align:left)
  let kinds=env-kinds.filter(k=>k not in ("proof","algorithm"))
  let envnum(n)=context{numbering(if query(selector(<pmihes-appendix>).before(here())).len()>0{"A.1"}else{"1.1"},calc.max(1,counter(heading).get().first()),calc.max(1,kinds.map(k=>counter(figure.where(kind:k)).get().first()).sum()))}
  show heading.where(level:1):h=>{if h.numbering!=none{for k in kinds{counter(figure.where(kind:k)).update(0)}};h}
  show figure.where(kind:"theorem"):set figure(numbering:envnum)
  show figure.where(kind:"lemma"):set figure(numbering:envnum)
  show figure.where(kind:"proposition"):set figure(numbering:envnum)
  show figure.where(kind:"corollary"):set figure(numbering:envnum)
  show figure.where(kind:"definition"):set figure(numbering:envnum)
  show figure.where(kind:"example"):set figure(numbering:envnum)
  show figure.where(kind:"remark"):set figure(numbering:envnum)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in kinds and e.numbering!=none and r.supplement==auto{
      let p=e.location()
      let pat=if query(selector(<pmihes-appendix>).before(p)).len()>0{"A.1"}else{"1.1"}
      link(r.target,[#e.supplement #numbering(pat,calc.max(1,counter(heading).at(p).first()),kinds.map(k=>counter(figure.where(kind:k)).at(p).first()).sum())])
    }else{r}
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9.4pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. — ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  set table(inset:3pt)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show figure.where(kind:"algorithm"):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let title-block()={
    align(center,block(above:0pt,below:8pt,text(size:13.6pt,upper(meta.title))))
    if has(g("subtitle")){align(center,text(size:10.5pt,g("subtitle")))}
  }
  if mode=="supplement"{
    title-block();head(tr("Supplementary material","Matériel supplémentaire"),s("supplementary"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:9.4pt,leading:2.1pt,entry-spacing:2.1pt)}else{s("bib_manual")};return
  }
  if mode=="cover-letter"{
    title-block()
    if named{block(authors.map(a=>a.name).join(", "));head(tr("Cover letter","Lettre de soumission"),s("cover-letter"))}
    return
  }
  title-block()
  if named and authors.len()>0{
    align(center,block(above:14pt,below:10pt,[#emph(tr("by","par")) #authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", ")]))
  }
  if named and has(g("dedication")){align(right,block(above:16pt,below:14pt,text(size:7.9pt,g("dedication"))))}
  let abs(t,v)=if has(v){block(above:8pt,below:6pt,[
    #set text(size:7.9pt)
    #align(center,strong(t))
    #set par(first-line-indent:11mm,spacing:1.6pt,leading:1.6pt)
    #v
  ])}
  abs(tr("ABSTRACT","RÉSUMÉ"),s("abstract"))
  abs(tr("RÉSUMÉ","ABSTRACT"),s("abstract-translation"))
  let front=[
    #if named and authors.any(a=>a.at("corresponding",default:false)){block([#super("*") #tr("Corresponding author","Auteur correspondant")])}
    #if named and has(s("funding")){block([#emph(tr("Fundings:","Financements :")) #s("funding")])}
    #if named and has(s("acknowledgements")){block([#emph(tr("Acknowledgments:","Remerciements :")) #s("acknowledgements")])}
    #if meta.keywords_list.len()>0{block([#emph(tr("Keywords:","Mots-clés :")) #meta.keywords_list.join(", ")])}
    #if has(g("msc_primary")) or has(g("msc_secondary")){block([#emph(tr("Mathematics Subject Classification (2020):","Classification mathématique (2020) :")) #g("msc_primary") #g("msc_secondary")])}
    #if has(g("translated_title")){block([#emph(tr("French title:","Titre anglais :")) #g("translated_title")])}
    #if has(g("translated_keywords")){block([#emph(tr("French keywords:","Mots-clés anglais :")) #g("translated_keywords")])}
    #if named{s("title-note")}
  ]
  if has(front){footnote(numbering:n=>[],front);counter(footnote).update(0)}
  let runin(doc)={
    if not has(doc){return}
    let pending=()
    let markers=()
    let flush(hs,ms)={
      for h in hs{
        block(width:100%,height:0pt,above:0pt,below:0pt,sticky:true,{show heading:_=>[];h})
        context [#if h.at("numbering",default:"1.1.")!=none{strong(numbering("1.1.",..counter(heading).get()));[ ]}#emph(h.body). — ]
      }
      for marker in ms{marker}
    }
    for n in doc.at("children",default:(doc,)){
      if n.func()==heading and n.at("depth",default:n.at("level",default:1))>1{
        if pending.len()>0{flush(pending,markers);parbreak();markers=()}
        pending=(n,)
      }
      else if pending.len()>0 and n.func() in (parbreak,[ ].func()){}
      else if pending.len()>0 and n.func() in ((context none).func(),metadata){markers.push(n)}
      else{if pending.len()>0{flush(pending,markers);pending=();markers=()};n}
    }
    if pending.len()>0{flush(pending,markers)}
  }
  runin(slots.body)
  s("tables");s("figures")
  if has(s("appendix")){
    [#metadata(none)<pmihes-appendix>]
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      for k in kinds{counter(figure.where(kind:k)).update(0)}
      block(above:12pt,below:9pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    s("appendix")
  }
  if named{
    head(tr("Author contributions","Contributions des auteurs"),s("author-contributions"))
  }
  head(tr("Data availability","Disponibilité des données"),safe("data-availability"))
  head(tr("Conflict of interest","Conflits d’intérêts"),safe("competing-interests"))
  head(tr("Declaration of AI Use","Déclaration d’utilisation de l’IA"),safe("ai-declaration"))
  if mode!="complete" and has(s("supplementary")){block(tr("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément."))}
  if mode!="complete" and named and has(s("cover-letter")){block(tr("The cover letter is supplied separately.","La lettre de soumission est fournie séparément."))}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr("References","Références"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:9.4pt,leading:2.1pt,entry-spacing:2.1pt)}else{s("bib_manual")}
  }
  if named{
    for a in authors{
      block(above:7pt,below:4pt, [#a.name#if a.at("corresponding",default:false){[ (#tr("Corresponding author","Auteur correspondant"))]}])
      for v in (units(a)+ (a.at("address",default:""),a.at("email",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:""))).filter(has){block(inset:(left:11mm),v)}
    }
    s("author-note")
  }
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);head(tr("Supplementary material","Matériel supplémentaire"),s("supplementary"))}
  if named and has(s("cover-letter")){
    if mode=="complete"{pagebreak(weak:true);head(tr("Cover letter","Lettre de soumission"),s("cover-letter"))}
  }
}
