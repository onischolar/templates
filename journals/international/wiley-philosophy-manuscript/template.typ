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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
    let ai=if mode in ("main","complete"){s(if named{"ai-declaration"}else{"anonymous-ai-declaration"})}else{[]}
    if entries.len()>0 or (mode in ("main","complete") and has(s("endnotes"))) or has(ai){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#str(e.n). #e.body])}
      if mode in ("main","complete") and has(s("endnotes")){s("endnotes")}
      if has(ai){block([*AI use disclosure:* #ai])}
    }
  }
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){align(center,block(width:100%,text(weight:"bold",meta.title)))}
  let author-info()=if named{
    set par(first-line-indent:0pt)
    for x in authors{
      block(width:100%,strong(x.name))
      let units=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if x.at("corresponding",default:false){block([Corresponding author#if has(x.at("email",default:"")){[: #x.email]}])}
      else if has(x.at("email",default:"")){block([Email: #x.email])}
      if has(x.at("orcid",default:"")){block([ORCID: #x.orcid])}
      if has(x.at("present_address",default:"")){block([Present address: #x.present_address])}
      if has(x.at("note",default:"")){block(x.note)}
      if has(x.at("address",default:"")) and not units.any(u=>u==x.address){block([Address: #x.address])}
    }
    if authors.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
  }
  let declarations()=if named{
    sec("acknowledgements",[Acknowledgments])
    sec("funding",[Funding disclosure])
    sec("conflicts",[Conflicts of interest])
    sec("author-note",[Author note])
  }
  let abs()={
    if has(s("abstract")){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  if mode=="title"{title();author-info();declarations();notes();return}
  if mode=="cover"{title();author-info();block(if g("article_type",d:"article")=="review"{[Review]}else{[Article]});sec("cover-letter",[Cover letter],allow:named);notes();return}
  if mode=="response"{sec("reviewer-response",[Response to reviewers],allow:named);notes();return}
  if mode=="supplement"{sec("supplementary",[Supplementary material]);notes();return}
  title()
  author-info()
  if mode=="complete" and named{declarations();if has(s("body")) or has(s("abstract")){pagebreak(weak:true);title()}}
  if has(g("word_count")){block([Word count: #g("word_count")])}
  abs()
  s("body")
  s("tables")
  s("figures")
  sec("appendix",[Appendix])
  if mode=="complete"{sec("supplementary",[Supplementary material]);sec("cover-letter",[Cover letter],allow:named);sec("reviewer-response",[Response to reviewers],allow:named)}
  else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if named and ("acknowledgements","funding","conflicts","author-note").any(k=>has(s(k))){block([Author disclosures and acknowledgments are supplied on the separate title page.])}
  }
  notes()
  bib()
}
