#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    if p.kind!=table{
      if p.above{p.captions;p.body}else{p.body;p.captions}
      if p.note!=none{block(text(size:9pt,p.note))}
      p.footnotes
    }
    else{
      p.words
      p.captions
      context{
        let key=here()
        let seq=counter("agriambi-table-note-seq")
        seq.update(0)
        {
          show footnote:f=>{
            seq.step()
            context{
              let n=seq.get().first()
              pdf.artifact([#metadata(f.location())<agriambi-note-suppress>])
              pdf.artifact([#metadata((key:key,n:n,body:f.body))<agriambi-table-note>])
              super(str(n))
            }
          }
          p.body
        }
        context for m in query(<agriambi-table-note>).map(x=>x.value).filter(v=>v.key==key){
          block(width:100%,text(size:9pt)[#super(str(m.n)) #m.body])
        }
      }
      if p.note!=none{block(text(size:9pt,p.note))}
      p.footnotes
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"original")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.01mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:6pt) if g("line_numbers",d:"on")=="on" and mode!="supplement"
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:15.6pt,below:15.6pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):h=>align(center,upper(h))
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,weight:"regular",style:"normal")
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:4pt)
  show table:set par.line(numbering:none)
  show table.cell:set text(size:9pt,weight:"regular")
  show table.cell:set par(leading:10.8pt,spacing:10.8pt,first-line-indent:0pt)
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{if not query(<agriambi-note-suppress>).any(m=>m.value==e.note.location()){e}}
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let required(k,l)={
    heading(numbering:none,l)
    if has(s(k)){s(k)}else{[Statement not provided.]}
  }
  let appendix()={
    section("supplementary",[Supplementary documents])
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none)[Literature cited]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)
  }
  if mode=="supplement"{appendix();refs();return}
  block(width:100%,align(right,if kind=="review"{[Literature Review]}else{[Original Article]}))
  block(width:100%,align(center,strong([#meta.title#if named and has(g("research_institution")){super("1")}])))
  if named{
    let offset=if has(g("research_institution")){2}else{1}
    block(width:100%,align(center,[
      #for (i,a) in authors.enumerate(){
        if i>0{[; ]}
        a.name
        if a.affiliation_list.len()>0 or has(a.at("orcid",default:"")) or has(a.at("email",default:"")){super(str(i+offset))}
      }
    ]))
    if has(g("research_institution")){block(width:100%)[#super("1")#g("research_institution")]}
    for (i,a) in authors.enumerate(){
      if a.affiliation_list.len()>0 or has(a.at("orcid",default:"")) or has(a.at("email",default:"")){
        block(width:100%)[#super(str(i+offset))#a.affiliation_list.map(u=>u.name).filter(has).join("; ")
          #if has(a.at("orcid",default:"")){[ ORCID: #a.orcid]}
          #if has(a.at("email",default:"")){[ — #a.email]}
        ]
      }
    }
  }
  if has(s("highlights")){block(width:100%)[#strong[HIGHLIGHTS:]];s("highlights")}
  if has(s("abstract")){block(width:100%)[#strong[ABSTRACT:]];s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%)[#strong[Key words:] #meta.keywords_list.join(", ")]}
  if has(g("title_pt")){block(width:100%,align(center,text(weight:"bold",lang:"pt",g("title_pt"))))}
  if has(s("abstract-pt")){block(width:100%)[#strong[RESUMO:]];text(lang:"pt",s("abstract-pt"))}
  if has(g("keywords_pt")){block(width:100%)[#strong[Palavras-chave:] #g("keywords_pt")]}
  {
    set par(first-line-indent:(amount:0.5cm,all:true))
    show heading:h=>{
      h
      if lower(number-text(h.body)) in ("methods","material and methods","materials and methods"){
        if named{s("ethics")}else{s("anonymous-ethics")}
      }
    }
    s("body")
  }
  s("tables");s("figures")
  context{
    if not query(heading).any(h=>lower(number-text(h.body)) in ("methods","material and methods","materials and methods")){
      section(if named{"ethics"}else{"anonymous-ethics"},[Ethics approval])
    }
  }
  if named{if has(s("body")) or has(s("author-contributions")){required("author-contributions",[Contribution of authors])}}
  else{section("anonymous-author-contributions",[Contribution of authors])}
  section(if named{"data-availability"}else{"anonymous-data-availability"},[Supplementary data availability])
  if has(s("body")) or has(s("competing-interests")) or has(s("anonymous-competing-interests")){
    required(if named{"competing-interests"}else{"anonymous-competing-interests"},[Conflict of interest])
  }
  if named{section("funding",[Financing statement]);section("acknowledgements",[Acknowledgments])}
  section("ai-use",[Use of artificial intelligence])
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{appendix()}
    else{block(width:100%,text(style:"italic")[Appendix and supplementary material are in the Supplementary documents export.])}
  }
  refs()
}
