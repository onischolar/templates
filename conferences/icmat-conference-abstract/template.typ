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
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:1in,top:56.7pt,bottom:56.7pt),numbering:none,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:3pt,spacing:5pt,first-line-indent:(amount:18pt,all:true))
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:8pt,below:5pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:10pt)
  if has(m("symposium")) or has(m("abstract_reference")){
    block(width:100%,below:8pt,{
      set par(first-line-indent:0pt,justify:false)
      text(size:9pt,[#m("symposium") #h(1fr)#m("abstract_reference") #m("presentation_type",d:"Oral")])
    })
  }
  block(width:100%,below:8pt,align(center,text(size:14pt,weight:"bold",[#if has(m("conference_edition")){[#m("conference_edition") ]}International Conference on Materials for Advanced Technologies])))
  if has(meta.title){block(width:100%,below:10pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  if people.len()>0{
    let p=m("presenter_name")
    block(width:100%,below:6pt,align(center,people.map(a=>[#if a.name==p{underline(a.name)}else{a.name}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,below:2pt,align(center,[#super(str(i+1)) #u]))}
  }
  s("abstract")
  s("body")
  if meta.keywords_list.len()>0{block(width:100%,[ #strong[Keywords:] #meta.keywords_list.join(", ")])}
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
  if has(m("symposium")){block(width:100%,[Symposium Category: #m("symposium")])}
  if has(m("word_count")){block(width:100%,[Word count: #m("word_count")])}
  if not meta.is_blind{
    let contacts=people.filter(a=>a.name==m("presenter_name") or a.at("corresponding",default:false))
    if has(m("presenter_contact")) or contacts.len()>0 or has(s("contact-details")){
      heading(numbering:none)[CONTACT/PRESENTING AUTHOR]
      if has(m("presenter_contact")){m("presenter_contact")}
      else{for a in contacts{block(width:100%,[ #a.name#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("email",default:"")){[, #a.email]}])}}
      if has(s("contact-details")){s("contact-details")}
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
  }
  if has(s("figures")) or has(s("tables")){
    context if counter(page).get().first()>1{
      block(width:100%,text(size:10pt,style:"italic",[ICMAT abstract text must fit on the first page. Shorten the body before uploading.]))
    }
    pagebreak(weak:true)
    s("figures")
    s("tables")
  }
  context if counter(page).get().first()>2{
    block(width:100%,text(size:10pt,style:"italic",[ICMAT permits the abstract text and a second illustration page. Reduce text or prepare separate supporting material before submitting.]))
  }
}
