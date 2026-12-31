#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:12pt,all:true))
  let captext(c)={show regex("[a-z]+"):x=>text(size:.8em,upper(x.text));c}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
  block(width:100%,below:9pt,{
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    align(center,text(meta.title,size:24pt,weight:"bold",hyphenate:false))
  })
  if not blind and authors.len()>0{
    block(width:100%,below:9pt,align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      for a in authors{
        strong(a.name)
        if has(unit(a)){linebreak();unit(a)}
        if has(a.at("email",default:"")){linebreak();link("mailto:"+a.email,a.email)}
        parbreak()
      }
    }))
  }
  if has(s("abstract")){
    block(width:100%,below:8pt,{
      set par(first-line-indent:0pt,leading:4.56pt,spacing:4.56pt,justify:true)
      text(weight:"bold",style:"italic")[Abstract];[ — ];s("abstract")
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:8pt,text(weight:"bold",style:"italic")[Keywords—#meta.keywords_list.join(", ")])
  }
  let nums(..a)={
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  let lead(h)=context if h.numbering!=none{[#counter(heading).display(h.numbering) #h.body]}else{h.body}
  show heading.where(depth:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,align(center,{
    set par(first-line-indent:0pt)
    set text(size:12pt,weight:"regular")
    captext(lead(h))
  }))
  show heading.where(depth:2):h=>block(above:9pt,below:5pt,sticky:true,{
    set par(first-line-indent:0pt)
    text(lead(h),size:12pt,style:"italic",weight:"regular")
  })
  show heading.where(depth:3):h=>block(above:7pt,below:4pt,sticky:true,text(lead(h),size:12pt,weight:"bold"))
  show heading.where(depth:4):h=>block(above:7pt,below:4pt,sticky:true,text(lead(h),size:12pt,style:"italic"))
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(numbering:"I",supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:c=>align(center,{
    if c.kind==image and c.numbering!=none{
      context [Figure #c.counter.display(c.numbering): #c.body]
    }else if c.kind==table{text(size:12pt,c)}else{c}
  })
  set table(stroke:.45pt,inset:(x:5pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  s("body")
  if has(s("appendix")){
    set heading(numbering:"I",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(depth:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,align(center,{
      set par(first-line-indent:0pt)
      set text(size:12pt,weight:"regular")
      context if h.numbering!=none{[#captext([Appendix #counter(heading).display(h.numbering)]) #h.body]}else{h.body}
    }))
    s("appendix")
  }
  if not blind and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
  if has(s("ai-use")){heading(numbering:none)[AI Disclosure];s("ai-use")}
  if has(slots.bibliography) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(slots.bibliography){render-bib(slots.bibliography,size:11pt,leading:4.18pt,entry-spacing:4.18pt)}
    else{s("bib_manual")}
  }
}
