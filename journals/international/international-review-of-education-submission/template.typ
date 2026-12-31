#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let fr=meta.lang_code.starts-with("fr")
  let tr(en,fr-t)=if fr{fr-t}else{en}
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):it=>emph(it.body)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:e=>context{if not query(<ire-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context{
    let start=here()
    counter("ire-table-note").update(0)
    {
      show footnote:f=>{
        counter("ire-table-note").step()
        context{
          let mark=numbering("a",counter("ire-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ire-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context{
      for m in query(selector(<ire-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))
  let identity()=if named{
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let details=aff+("department","address","location","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (#tr("Corresponding author","Auteur correspondant"))]}#for v in details{linebreak();v}])
    }
  }
  let disclosures()={
    if named{
      section(tr("Acknowledgements","Remerciements"),"acknowledgements")
      section(tr("Funding","Financement"),"funding")
      section(tr("Author contributions","Contributions des auteurs"),"author-contributions")
    }
    let safe(k)=if named{k}else{k+"-blind"}
    section(tr("Competing interests","Conflits d’intérêts"),safe("conflicts"))
    section(tr("Ethics approval","Approbation éthique"),safe("ethics"))
    section(tr("AI disclosure","Déclaration d’utilisation de l’IA"),safe("ai-use"))
    section(tr("Data availability","Disponibilité des données"),"data-availability")
  }
  let abstract()={
    section(tr("Abstract","Résumé"),"abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#tr("Keywords","Mots-clés"): #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr("References","Références"))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let body()={
    if present("body"){oni-run-in-headings(s("body"),levels:(4,5,6,7,8,9))}
    s("figures")
    s("tables")
    if present("appendix"){counter(heading).update(0);set heading(numbering:(..n)=>[#tr("Appendix","Annexe") #numbering("A.1",..n.pos())]);s("appendix")}
  }
  let supp()={section(tr("Supplementary material","Matériel supplémentaire"),"supplement");s("supplementary")}
  if mode=="title"{title();identity();disclosures()}
  else if mode=="supplement"{title();supp()}
  else{
    title()
    if named{identity();if mode=="manuscript"{disclosures()};pagebreak(weak:true)}
    if g("article_type",d:"article")=="book-review" and has(g("book_details")){block([#g("book_details")])}
    abstract()
    body()
    if not named or mode=="complete"{disclosures()}
    refs()
    if mode=="complete"{supp()}else if present("supplement") or present("supplementary"){block(tr([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.]))}
  }
}
