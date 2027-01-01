#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let m(k)=meta.at(k,default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup()
  let marks(i)="*"*(i+1)
  let short=if has(m("running_title")){m("running_title")}else{meta.title}
  let who=if named and has(m("running_authors")){m("running_authors")}else{short}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:1in+1.6cm,right:8.5in-13cm-(1in+1.6cm),top:1in+22pt,bottom:11in-19cm-(1in+22pt)),header-ascent:14pt,footer-descent:6mm,
    header:context{if here().page()>1{
      set text(size:8pt)
      let even=calc.even(here().page())
      grid(columns:(auto,1fr,auto),align:(left,center,right),if even{counter(page).display()}else{[]},if even{who}else{short},if even{[]}else{counter(page).display()})
    }},footer:context{if here().page()==1{align(center,text(size:7pt,counter(page).display()))}})
  set text(font:latin-serif.slice(4),size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:10pt,all:false),justify:true,leading:2pt,spacing:2pt)
  set heading(numbering:"1.1.")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:1):set text(weight:"regular",size:10pt)
  show heading.where(level:1):set block(above:8.4pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>smallcaps(it)
  show heading.where(level:2):h=>context strong([#counter(heading).display(h.numbering) #h.body. ])
  show heading.where(level:3):h=>context emph([#counter(heading).display(h.numbering) #h.body. ])
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4):h=>[#h.body. ]
  show heading.where(level:5):h=>[#h.body. ]
  show footnote.entry:set text(size:8pt)
  set figure(gap:5pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:3pt)
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let title-sheet()={
    block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",upper(meta.title))))
    if named and authors.len()>0{
      block(width:100%,below:6pt,align(center,authors.enumerate().map(((i,a))=>[#upper(a.name)#super(marks(i))]).join(", ",last:" and ")))
      block(width:100%,below:12pt,{
        set align(center);set text(size:8pt);set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:4pt)
        for (i,a) in authors.enumerate(){
          let entries=unit(a)+("department","address","location").map(k=>a.at(k,default:"")).filter(has).dedup()
          if entries.len()>0{[#super(marks(i)) #entries.join(", ")];parbreak()}
          if has(a.at("email",default:"")){[#text("E-mail: ")#link("mailto:"+a.email,a.email)];parbreak()}
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
        }
      })
    }
  }
  if mode=="cover"{title-sheet();if named{part("cover-letter",[Letter for the editors])};return}
  v(42pt)
  title-sheet()
  block(width:100%,above:8pt,below:10pt,{
    set text(size:8pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("abstract")){[#strong[Abstract.] #s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[#strong[Key Words and Phrases:] #meta.keywords_list.join(", ").];parbreak()}
    [#strong[2020 Mathematics Subject Classification:] #m("msc")]
  })
  oni-run-in-headings(s("body"),levels:(2,3,4,5));s("figures");s("tables")
  part("notes",[Additional notes])
  if named{part("funding",[Funding]);part("acknowledgements",[Acknowledgements])}
  part(if named{"ai-declaration"}else{"ai-declaration-blind"},[AI use disclosure])
  if has(s("appendix")){{set heading(numbering:"A.1.");counter(heading).update(0);oni-run-in-headings(s("appendix"),levels:(2,3,4,5))}}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:3pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  part("figure-legends",[Figure legends]);part("table-legends",[Table legends])
  part("supplementary-caption",[Supplementary material captions]);part("supplement",[Supplementary material])
  if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);title-sheet();part("cover-letter",[Letter for the editors])}
}
