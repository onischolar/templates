#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let vmeta(k,d:"")=meta.at(k,default:d)
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let filled(k)=has(part(k))
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let express=vmeta("paper_type",d:"peer")=="express"
  let meeting=vmeta("conference_name")
  let details=vmeta("conference_details")
  let number=vmeta("paper_number")
  let short-title=if vmeta("short_title")!=""{vmeta("short_title")}else{meta.title}
  let names=authors.map(a=>a.name)
  let surnames=authors.map(a=>a.at("family",default:a.name.split(" ").last()))
  let running=if vmeta("running_authors")!=""{vmeta("running_authors")}else{surnames.join(", ",last:", and ")}
  set document(title:meta.title,author:names)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:2pt,spacing:8pt,justify:true)
  set page(paper:"a4",margin:(left:72pt,right:72pt,top:105pt,bottom:111pt),columns:2,
    header-ascent:14pt,header:context if counter(page).get().first()>1{
      set text(font:("Helvetica",)+latin-sans,size:9.2pt)
      let running-left=if blind or surnames.len()==0{[]}else if measure(running).width>216pt{[#surnames.first() et al.]}else{running}
      grid(columns:(1fr,1fr),column-gutter:18pt,align:(left,right),running-left,short-title)
    },
    footer-descent:19pt,footer:context if counter(page).get().first()>1{
      set text(font:("Helvetica",)+latin-sans,size:9.2pt)
      set par(first-line-indent:0pt,justify:false,leading:2.8pt,spacing:2.8pt)
      align(center,{
        if meeting!=""{meeting;linebreak()}
        if details!=""{details;linebreak()}
        [Page #counter(page).display("1") of #counter(page).final().first()]
      })
    })
  set columns(gutter:19pt)
  set heading(numbering:"1.1",supplement:[Section])
  show heading:set text(font:("Helvetica",)+latin-sans,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show heading:set block(above:12pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:2):set text(size:9.2pt)
  show heading.where(level:3):set text(size:9.2pt)
  show heading.where(level:1).or(heading.where(level:2)): hd=>context block(width:100%,sticky:true,{
    if hd.numbering!=none{grid(columns:(17pt,1fr),counter(heading).display(hd.numbering),hd.body)}else{hd.body}
  })
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:true,leading:2pt)
  show figure.caption.where(position:top): cap=>block(width:100%,sticky:true,{
    cap
    v(3pt)
  })
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(gap:8pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:3pt,align:left+top)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show raw.where(block:true):oni-raw-block
  let title-zone()=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    line(length:100%,stroke:1.2pt)
    v(12pt)
    grid(columns:(57pt,1fr,57pt),align:(left+top,center+top,right+top),
      if filled("conference-mark"){
        // This is an optional author-authorized image or mark, never bundled with the template.
        block(width:57pt,{show figure.caption:none;part("conference-mark")})
      }else{[]},
      {
        set text(font:("Helvetica",)+latin-sans)
        text(size:15.8pt)[Audio Engineering Society]
        v(4pt)
        if express {text(size:33pt)[Convention Express];linebreak();text(size:33pt)[Paper]}
        else{text(size:33pt)[Convention Paper]}
        if not blind and express and has(number){linebreak();text(size:11pt,number)}
        if meeting!=""{linebreak();text(size:11pt,[Presented at the #meeting])}
        if details!=""{linebreak();text(size:11pt,details)}
      },[])
    if not blind and has(vmeta("publication_notice")){
      v(4pt)
      block(width:100%,{
        set text(size:9pt,style:"italic")
        set par(first-line-indent:0pt,justify:true,leading:2pt)
        vmeta("publication_notice")
      })
    }
    v(5pt)
    line(length:100%,stroke:1.2pt)
    v(5pt)
    block(width:100%,below:9pt,text(font:("Helvetica",)+latin-sans,size:15.8pt,weight:"bold",meta.title))
    if authors.len()>0{
      let units=()
      let ids=()
      for a in authors {
        let aa=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="")
        let nn=()
        for x in aa {if not units.contains(x){units.push(x)};nn.push(units.position(y=>y==x)+1)}
        ids.push(nn)
      }
      let bylines=authors.enumerate().map(((i,a))=>[#a.name#if ids.at(i).len()>0{super(ids.at(i).map(str).join(","))}])
      bylines.join(", ",last:" and ")
      if units.len()>0{
        v(7pt)
        for (i,u) in units.enumerate(){block(text(size:9pt,style:"italic",[#super(str(i+1))#u]))}
      }
      let cor=authors.find(a=>a.at("corresponding",default:false))
      if cor==none{cor=authors.find(a=>has(a.at("email",default:"")))}
      if cor!=none and has(cor.at("email",default:"")){
        v(5pt)
        text(size:9pt,[Correspondence: #cor.name (#cor.email)])
      }
    }
    if filled("abstract"){
      v(9pt)
      block(width:100%,below:5pt,sticky:true,text(size:9.2pt,font:("Helvetica",)+latin-sans,weight:"bold")[ABSTRACT])
      set par(first-line-indent:0pt,justify:true,leading:2pt)
      part("abstract")
    }
    if meta.keywords_list.len()>0{
      block(width:100%,text(size:9.2pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))
    }
  })
  place(top,scope:"parent",float:true,title-zone())
  counter(figure.where(kind:image)).update(0)
  part("body")
  for k in ("figures","tables"){if filled(k){part(k)}}
  if not blind and (filled("acknowledgements") or filled("funding")){
    heading(numbering:none)[Acknowledgements]
    if filled("acknowledgements"){part("acknowledgements")}
    if filled("funding"){part("funding")}
  }
  if filled("ai-use"){heading(numbering:none)[AI disclosure];part("ai-use")}
  if filled("appendix"){
    counter(heading).update(0)
    let a=part("appendix")
    let nodes=a.at("children",default:(a,))
    let headed=nodes.any(x=>x.func()==heading and x.depth==1)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):hd=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(hd.location()).first())#if hd.body not in ([],[Appendix]){[: #hd.body]}])
    if not headed{heading(level:1)[Appendix]}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    let appno(n)=[#numbering("A",calc.max(1,counter(heading).get().first())).#n]
    set figure(numbering:appno)
    set math.equation(numbering:n=>[(#appno(n))])
    a
  }
  if filled("bibliography") or filled("bib_manual"){
    heading(numbering:none)[References]
    if filled("bibliography"){render-bib(part("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:16pt)}
    else{part("bib_manual")}
  }
}
