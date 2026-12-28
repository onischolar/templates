#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let author-list=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=author-list.map(units).flatten().dedup()
  let a4=meta.at("paper_size",default:"a4")=="a4"
  let margin=if a4{(top:25mm,bottom:30mm,left:24mm,right:25mm)}else{(top:15mm,bottom:24mm,left:27mm,right:27mm)}
  set document(title:meta.title,author:author-list.map(a=>a.name))
  set page(paper:if a4{"a4"}else{"us-letter"},margin:margin,numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",top-edge:.85em,bottom-edge:-.15em,hyphenate:true)
  set par(justify:true,leading:4.45pt,spacing:4.45pt,first-line-indent:(amount:10.5pt,all:false))
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:14pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  if has(meta.title){
    block(width:100%,above:8pt,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))
  }
  if author-list.len()>0{
    block(width:100%,below:6pt,align(center,text(size:12pt,author-list.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]))))
    for (i,u) in orgs.enumerate(){
      block(width:100%,below:4pt,align(left,[#super(str(i+1))#h(2pt)#u#if author-list.filter(a=>u in units(a) and has(a.at("email",default:""))).len()>0{[, #author-list.filter(a=>u in units(a) and has(a.at("email",default:""))).map(a=>a.email).join("; ")]}]))
    }
    for a in author-list.filter(a=>units(a).len()==0 and has(a.at("email",default:""))){block(width:100%,below:4pt,a.email)}
    if has(meta.at("presenter_contact",default:"")){block(width:100%,below:4pt,meta.presenter_contact)}
    if has(s("contact-details")){s("contact-details")}
  }
  let record-art(f)=context {
    let a=oni-parts(f)
    pdf.artifact([#metadata(if a==none {(raw:true,body:f)} else {(raw:false,parts:a)})<conference-artwork>])
  }
  let record-table(t)=pdf.artifact([#metadata((raw:true,body:t))<conference-artwork>])
  {
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,[ #strong[Keywords:] #meta.keywords_list.join(", ")])}
  s("body")
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none)[Acknowledgments]
    s("acknowledgements")
  }
  if has(s("appendix")){
    context{
      let old-f=counter(figure.where(kind:image)).get()
      let old-t=counter(figure.where(kind:table)).get()
      let old-e=counter(math.equation).get()
      let ap=s("appendix")
      let pieces=ap.fields().at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{numbering("A.1",i+1,..ns.pos().slice(1))})
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:8pt,below:4pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
          show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
      counter(figure.where(kind:image)).update(old-f)
      counter(figure.where(kind:table)).update(old-t)
      counter(math.equation).update(old-e)
    }
  }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:14pt)}
    else{render-bib(s("bib_manual"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:14pt)}
  }
  pdf.artifact([#metadata(none)<coolchips-text-end>])
  context {
    let artwork=query(<conference-artwork>).map(x=>x.value)
    if artwork.len()>0 or has(s("tables")) or has(s("figures")){
      pagebreak(weak:true)
      for a in artwork{if a.raw{a.body}else{oni-figure-layout(a.parts)}}
      s("tables")
      s("figures")
    }
  }
  pdf.artifact([#metadata(none)<coolchips-art-end>])
  context {
    let text-pages=counter(page).at(<coolchips-text-end>).first()
    let total-pages=counter(page).at(<coolchips-art-end>).first()
    if text-pages>2 {
      block(width:100%,text(size:10pt,style:"italic",[COOL Chips allows at most two pages of extended-abstract text and references. Shorten the text before uploading.]))
    }
    if total-pages>3 {
      block(width:100%,text(size:10pt,style:"italic",[COOL Chips extended abstracts are limited to three pages. Reduce text or move additional results into the full paper before uploading.]))
    }
  }
}
