#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let tr(en,fr-text)=en
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#c.supplement#if n!=none{[ #n]}. #c.body])
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  if named{
    set par(first-line-indent:0pt)
    let corr=people.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=people.position(a=>has(a.at("email",default:"")))}
    for (i,a) in people.enumerate(){
      block(width:100%,a.name)
      for u in a.at("affiliation_list",default:()){block(u.name)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      for v in (a.at("email",default:""),a.at("address",default:"")){if has(v){block(v)}}
      if i==corr{block(tr([Corresponding author],[Auteur correspondant]))}
    }
  }
  section(tr([Abstract],[Résumé]),"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong(tr([Keywords:],[Mots-clés :])) #meta.keywords_list.join("; ")])}
  s("body");s("figures");s("tables")
  if named{
    section(tr([Acknowledgments],[Remerciements]),"acknowledgements")
    section(tr([Funding],[Financement]),"funding")
    section(tr([Notes on contributors],[Notes sur les auteurs]),"author-note")
  }
  section(tr([Disclosure statement],[Déclaration d’intérêts]),if named{"conflicts"}else{"conflicts-blind"})
  section(tr([Data availability],[Disponibilité des données]),if named{"data-availability"}else{"data-availability-blind"})
  let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
  if present(ai){section("Declaration of generative AI use",ai)}
  else if g("ai_not_used",d:false){heading(numbering:none,[Declaration of generative AI use]);[The authors report generative AI was not used in their research or preparation of this manuscript.]}
  section("Notes","notes")
  if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[Bibliography])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if present("appendix"){{
    let append-label=[Appendix]
    set heading(numbering:(..n)=>if n.pos().len()==1{[#append-label #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:append-label)
    counter(heading).update(0)
    s("appendix")
  }}
  section(tr([Supplemental material],[Matériel supplémentaire]),"supplement")
}
