#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let published=m("document_part",d:"review")=="published"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:2pt,spacing:4pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:8pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(align:left+top,inset:3pt)
  set math.equation(numbering:"(1)")
  if has(meta.title){block(width:100%,below:8pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  if people.len()>0{
    block(width:100%,below:5pt,align(center,text(size:12pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]))))
    for (i,u) in orgs.enumerate(){block(width:100%,below:2pt,align(center,text(style:"italic",[#super(str(i+1))#u])))}
    for a in people{
      let address=a.at("address",default:a.at("location",default:""))
      let parts=(address,a.at("phone",default:""),a.at("email",default:"")).filter(has)
      if parts.len()>0{block(width:100%,below:3pt,align(center,[#a.name: #parts.join([; ])]))}
    }
    let presenter=(m("presenter_address"),m("presenter_phone"),m("presenter_email")).filter(has)
    if presenter.len()>0{block(width:100%,below:4pt,align(center,[Correspondence: #presenter.join([; ])]))}
  }
  let collect-figure(f)=context{
    let p=oni-parts(f)
    if p==none{pdf.artifact([#metadata((raw:true,body:f))<drc-artwork>])}
    else{pdf.artifact([#metadata((raw:false,parts:p))<drc-artwork>])}
    if published{block(width:100%,text(style:"italic",[Artwork omitted from the EMC text-only publication abstract. Select the review version to export it.]))}
  }
  let collect-table(t)={
    pdf.artifact([#metadata((raw:true,body:t))<drc-artwork>])
    if published{block(width:100%,text(style:"italic",[Table omitted from the EMC text-only publication abstract. Select the review version to export it.]))}
  }
  {
    show figure.where(kind:image):collect-figure
    show figure.where(kind:table):collect-figure
    show table:collect-table
    s("abstract")
    s("body")
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("appendix")){
      context{
        let old-f=counter(figure.where(kind:image)).get()
        let old-t=counter(figure.where(kind:table)).get()
        let old-e=counter(math.equation).get()
        let ap=s("appendix")
        let nodes=ap.fields().at("children",default:(ap,))
        let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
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
            nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
          }
        }
        counter(figure.where(kind:image)).update(old-f)
        counter(figure.where(kind:table)).update(old-t)
        counter(math.equation).update(old-e)
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    if not published{v(1fr)}
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{render-bib(s("bib_manual"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
  }
  context{
    let artwork=query(<drc-artwork>).map(q=>q.value)
    if published{
      if has(s("figures")) or has(s("tables")){
        block(width:100%,text(style:"italic",[Illustrations are excluded from the EMC text-only publication abstract. Select the review version to export the supplied figures and tables.]))
      }
    }else if artwork.len()>0 or has(s("figures")) or has(s("tables")){
      pagebreak(weak:true)
      for item in artwork{
        if item.raw{item.body}else{oni-figure-layout(item.parts)}
      }
      s("figures")
      s("tables")
    }
  }
}
