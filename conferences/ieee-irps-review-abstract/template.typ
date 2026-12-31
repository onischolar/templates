#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let a4=m("paper_size",d:"letter")=="a4"
  let setup=(paper:if a4{"a4"}else{"us-letter"},margin:39.7pt,numbering:none,header:none,footer:none)
  let width=if a4{210mm - 79.4pt}else{8.5in - 79.4pt}
  let height=if a4{297mm - 79.4pt}else{11in - 79.4pt}
  set page(..setup,columns:2)
  set columns(gutter:35.45pt)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:.85em,bottom-edge:-.15em,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:10pt,all:true))
  let front={
    set par(justify:false,leading:3pt,spacing:3pt,first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:8pt,align(center,text(size:24pt,meta.title)))}
    if people.len()>0{
      block(width:100%,below:5pt,align(center,text(size:11pt,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]))))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,text(size:10pt,[#super(str(i+1)) #u])))}
      let mails=people.map(a=>a.at("email",default:"")).filter(has)
      if mails.len()>0{block(width:100%,below:3pt,align(center,text(size:10pt,mails.join("; "))))}
    }
  }
  context{
    if measure(front,width:width).height>height - 40pt{
      set page(..setup,columns:1)
      front
    }else{place(top,scope:"parent",float:true,clearance:8pt,front)}
  }
  set heading(numbering:"I.A")
  show heading:set text(size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):it=>context{
    let title=if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body]}
    block(width:100%,sticky:true,above:6pt,below:4pt,align(center,smallcaps(title)))
  }
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:2):set block(above:6pt,below:3pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:10pt)
  if has(s("abstract")){
    block(width:100%,below:5pt,{
      set text(size:10pt,weight:"bold")
      set par(first-line-indent:(amount:10pt,all:true),justify:true)
      [#emph[Abstract]—#s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,below:5pt,text(size:10pt,weight:"bold",[#emph[Keywords]—#meta.keywords_list.join(", ")]))}
  s("body")
  if (not meta.is_blind and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgment]
    if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("ai-declaration")){s("ai-declaration")}
  }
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
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
  }
  if has(s("tables")) or has(s("figures")){
    pagebreak(weak:true)
    s("tables")
    s("figures")
  }
  context if counter(page).get().first()>2{
    block(width:100%,text(size:10pt,style:"italic",[The regular abstract is limited to two pages. Shorten the text or prepare the appropriate full paper before submission.]))
  }
}
