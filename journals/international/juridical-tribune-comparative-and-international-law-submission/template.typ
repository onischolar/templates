#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("acknowledgements","funding","ethics","data-availability","conflicts","ai-declaration","author-contributions"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:1cm,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show ref: set text(weight:"bold")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt,justify:true)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,t)
  let sec(k,l)=if has(s(k)){head(l);s(k)}
  let title()=if has(meta.title){block(width:100%,below:27.6pt,sticky:true,align(center,text(size:14pt,weight:"bold",upper(meta.title))))}
  let names()=if a.len()>0{
    for x in a{
      let family=x.at("family",default:"")
      let given=x.at("given",default:"")
      let split=x.name.split(" ")
      let supplied=g("author_display_names").split(";")
      let i=a.position(y=>y==x)
      let shown=if has(g("author_display_names")) and has(supplied.at(i,default:"")){supplied.at(i)}else if has(family) and has(given){given+" "+upper(family)}else{x.name}
      block(width:100%,align(right,[
        #set text(weight:"bold")
        #if has(x.at("title",default:"")){[#x.title ]}
        #shown
      ]))
      let u=x.at("affiliation_list",default:()).map(y=>y.name).filter(has)
      block(width:100%,align(right,text(weight:"bold",style:"italic",u.join("; ")+if has(x.at("email",default:"")){"; "+x.email}else{""})))
      if has(x.at("orcid",default:"")){block(width:100%,align(right,[ORCID: #x.orcid]))}
      if has(x.at("present_address",default:"")){block(width:100%,align(right,[Present address: #x.present_address]))}
      if has(x.at("note",default:"")){block(width:100%,align(right,x.note))}
    }
  }
  let front()={
    title();names()
    if has(s("abstract")){v(24pt,weak:true);block(width:100%,text(style:"italic",s("abstract")))}
    if meta.keywords_list.len()>0{v(24pt,weak:true);block(width:100%,text(style:"italic",[*Keywords:* #meta.keywords_list.join(", ")]))}
    if has(g("jel_codes")){block(width:100%,[*JEL Classification:* #g("jel_codes")])}
  }
  let regs()={sec("author-contributions",[Author contributions]);sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding]);sec("ethics",[Ethics statement]);sec("data-availability",[Data availability]);sec("conflicts",[Conflicts of interest]);sec("ai-declaration",[AI disclosure])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([Bibliography]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    let p=s("appendix")
    set heading(supplement:[Appendix],numbering:"A.1")
    show heading.where(level:1):h=>context {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    p
  }
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{counter("export-table-note").step();context{let mark=numbering("a",counter("export-table-note").get().first());[#super(mark+")")#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]}}
      body
    }
    context for m in query(selector(<export-table-note>).after(start).before(here())){block(width:100%,[ #super(m.value.mark+")") #m.value.body])}
  }
  show footnote.entry:f=>context if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}
  show: oni-figures.with(layout:p=>if p.kind==table{p.words;p.captions;table-body(p.body);if p.note!=none{block(p.note)}}else{oni-figure-layout(p)})
  if part=="source-links"{title();head([Links to bibliographic sources]);s("source-links");return}
  if part=="title"{front();return}
  if part=="complete" or part=="main"{
    front();s("body");s("tables");s("figures");appendix();regs();refs()
    if part=="complete"{sec("source-links",[Links to bibliographic sources]);sec("supplementary",[Supplementary material])}
    else if has(s("source-links")){block([Links to bibliographic sources are supplied separately.])}
  }
}
