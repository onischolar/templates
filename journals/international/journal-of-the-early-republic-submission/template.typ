#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:false)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let contact(a)=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
  let affiliation(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let author-line()=if named and authors.len()>0{
    block(width:100%,align(center,authors.map(a=>a.name).join(", ")))
    if authors.any(a=>a.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(a=>a.at("equal_contribution",default:false)).map(a=>a.name).join(", ")])}
    for a in authors{
      let details=contact(a)
      if details.len()>0 or a.at("corresponding",default:false){block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])}
    }
    section("contact-details",[Contact details]);section("present-address",[Present address])
  }
  let affiliation-line()=if named{
    for a in authors{let us=affiliation(a);if us.len()>0{block([#a.name: #us.join("; ")])}}
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    if named{section("funding",[Funding]);section("conflicts",[Competing interests]);section("ai-use",[AI disclosure]);section("author-note",[Author note])}
    else{section("conflicts-blind",[Competing interests]);section("ai-use-blind",[AI disclosure])}
  }
  let manual-refs()=if has(s("bib_manual")){section("bib_manual",[References])}
  let all-refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Bibliography]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
  }
  let notes-counter=counter("submission-endnotes")
  show footnote:f=>context{
    notes-counter.step()
    context{let n=notes-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<submission-note>]}
  }
  show footnote.entry:none
  let table-body(body,after:none)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context for m in query(selector(<export-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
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
  let notes()=context{
    let entries=query(<submission-note>).map(v=>v.value)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#str(e.n). #e.body])}
      s("endnotes")
    }
  }
  if mode=="title"{title();author-line();affiliation-line();abstract();if named{section("acknowledgements",[Acknowledgements])};declarations();return}
  if mode=="cover"{if named{title();author-line();section("cover-letter",[Cover letter])};return}
  if mode=="response"{if named{section("reviewer-response",[Response to reviewers])};return}
  if mode=="supplement"{section("supplementary",[Supplementary material]);notes();return}
  title()
  author-line();affiliation-line()
  if has(g("word_count")){block([Word count: #g("word_count")])}
  if mode=="complete"{abstract()}else if has(s("abstract")){block([The abstract and contact information are supplied separately.])}
  s("body");s("figures");s("tables");section("appendix",[Appendix])
  if named{section("acknowledgements",[Acknowledgements])}
  declarations()
  if mode=="complete"{section("supplementary",[Supplementary material]);if named{section("cover-letter",[Cover letter]);section("reviewer-response",[Response to reviewers])}}
  else if has(s("supplementary")){block([Supplementary material is supplied separately.])}
  notes()
  if mode=="complete"{all-refs()}else{manual-refs()}
}
