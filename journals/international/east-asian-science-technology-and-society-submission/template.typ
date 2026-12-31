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
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{
    if not query(<ire-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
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
      block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (#"Corresponding author")]}#for v in details{linebreak();v}])
    }
  }
  let disclosures()={
    if named{
      section("Acknowledgements","acknowledgements")
      section("Funding","funding")
      section("Author contributions","author-contributions")
    }
    let safe(k)=if named{k}else{k+"-blind"}
    section("Disclosure statement",safe("conflicts"))
    section("Ethics approval",safe("ethics"))
    section("AI disclosure",safe("ai-use"))
    section("Data availability","data-availability")
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#"Keywords": #meta.keywords_list.join(", ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,"References")
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let body()={
    s("body")
    s("figures")
    s("tables")
  }
  let appendix()=if present("appendix"){counter(heading).update(0);set heading(numbering:(..n)=>[#"Appendix" #numbering("A.1",..n.pos())]);s("appendix")}
  let supp()={section("Supplementary material","supplement");s("supplementary")}
  if mode=="title"{title();identity()}
  else if mode=="supplement"{title();supp()}
  else{
    title()
    if named{identity();pagebreak(weak:true)}
    abstract()
    body()
    disclosures()
    refs()
    appendix()
    if mode=="complete"{supp()}else if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
  }
}
