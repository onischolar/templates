#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let english=g("paper_language",d:"ja")=="en"
  let face=if english{("Times New Roman",)+latin-serif}else{zh-serif}
  let sans=if english{("Arial",)+latin-sans}else{zh-strong}
  let ord(a)=units(a).map(u=>str(orgs.position(x=>x.name==u.name)+1)).join(",")
  let contact=if named{g("contact")}else{""}
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:17mm,right:17mm),numbering:none,columns:2,
    header:line(length:100%,stroke:.5pt),header-ascent:5mm,
    footer-descent:6mm,
    footer:context align(center,text(font:face,size:10pt,[-#counter(page).display("1")-])))
  set columns(gutter:6mm)
  set text(font:face,size:9pt,lang:if english{"en"}else{"ja"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,justify:true,leading:3pt,spacing:3pt)
  set heading(numbering:(..n)=>{
    if n.pos().len()==1 {numbering("1.",..n)}
    else if n.pos().len()==2 {numbering("1.1",..n)}
    else if n.pos().len()==3 {numbering("(1)",n.pos().last())}
    else {numbering("1.1",..n)}
  })
  show heading:set text(font:sans,size:9pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:2):set text(size:10pt)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  set figure(gap:4pt)
  set figure.caption(separator:[: ])
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[図]})
  set table(inset:3pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  let cell(a)={
    align(center,{
      text(size:12pt,[#a.name#if has(ord(a)){super("*"+ord(a))}])
      if not english and has(a.at("name_en",default:"")){parbreak();text(font:latin-serif,size:9pt,a.name_en)}
      for u in units(a){
        parbreak()
        text(size:12pt,[#if orgs.len()>0{super("*"+str(orgs.position(o=>o.name==u.name)+1))} #u.name])
        if not english and has(u.at("name_en",default:"")){parbreak();text(font:latin-serif,size:9pt,u.name_en)}
      }
    })
  }
  let ab=if has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,{
      text(size:16pt,meta.title)
      if has(g("subtitle")){parbreak();text(size:14pt,g("subtitle"))}
      if not english and has(g("title_en")){parbreak();text(font:latin-serif,size:12pt,g("title_en"))}
    })
    if authors.len()>0{
      v(5pt)
      grid(columns:range(calc.min(3,authors.len())).map(_=>1fr),column-gutter:5mm,row-gutter:6pt,..authors.map(cell))
    }
    if has(ab){
      v(8pt)
      block(width:100%,inset:(left:10mm,right:10mm),{
        set par(first-line-indent:1em,justify:true,leading:3pt,spacing:3pt)
        ab
      })
    }
    v(8pt)
  })
  if has(contact){
    place(bottom,scope:"column",float:true,block(width:100%,{
      set text(font:face,size:9pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      line(length:100%,stroke:.5pt)
      if english{[Contact: ]}else{[連絡先：]}
      contact
    }))
  }
  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none,if english{[Acknowledgments]}else{[謝辞]});s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,if english{[References]}else{[参考文献]})
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:9pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:if english{[Appendix]}else{[付録]})
    s("appendix")
  }
}

