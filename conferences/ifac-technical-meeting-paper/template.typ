#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-units(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(author-units).flatten().dedup()
  let star(i)=if i==none{""}else{"*"*(i+1)}
  let names=authors.map(a=>{
    let marks=author-units(a).map(u=>star(units.position(x=>x==u)))
    [#a.name#if marks.len()>0{super(marks.join(","))}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(x:15mm,y:25mm),header:none,footer:none,numbering:none)
  set columns(gutter:5mm)
  set text(font:latin-serif,size:10pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:10pt,justify:true)
  let centered(b,size,lead,gap,bold:false,italic:false)=block(width:100%,above:gap,below:0pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(b,size:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"}))
  })
  let keys=meta.at("keywords_list",default:())
  let front=block(width:100%,{
    v(10mm)
    align(center,block(width:150mm,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
      centered(meta.title,14pt,3pt,0pt,bold:true)
      if names.len()>0{
        centered(names.join([, ]),10pt,2pt,16pt,bold:true)
        for (i,u) in units.enumerate(){
          let es=authors.filter(a=>u in author-units(a) and a.at("email",default:"")!="").map(a=>link("mailto:"+a.email,a.email))
          centered([#super(star(i))#u#if es.len()>0{[ (#es.join([; ]))]}],10pt,2pt,3pt,italic:true)
        }
      }
      if "abstract" in slots or keys.len()>0{
        v(8pt)
        line(length:100%,stroke:.5pt)
        v(8pt)
        if "abstract" in slots{align(left,block(width:100%,[*Abstract:* #slots.abstract]))}
        if keys.len()>0{align(left,block(width:100%,above:5pt,[*Keywords:* #keys.join(", ").]))}
        v(8pt)
        line(length:100%,stroke:.5pt)
      }
    }))
  })
  place(top,scope:"parent",float:true,clearance:8pt,front)
  set heading(numbering:"1.1")
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading:set text(size:10pt,weight:"regular")
  show heading.where(level:1):head=>{
    let n=if head.numbering!=none{context counter(heading).display("1.")}else{[]}
    block(width:100%,sticky:true,align(center,[#n#if head.numbering!=none{h(.55em)}#upper(head.body)]))
  }
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(style:"italic",weight:"regular",size:9pt)
  set figure(gap:10pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:top):c=>align(center,underline(c))
  show figure.caption.where(position:bottom):c=>context block(width:100%,align(left,{ set par(hanging-indent:measure([#c.supplement #c.counter.display(c.numbering).#h(.25em)]).width); c }))
  set table(stroke:.35pt,inset:2.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if not meta.is_blind and ("acknowledgements" in slots or meta.at("funding",default:"")!=""){
    heading(numbering:none)[Acknowledgements]
    if "acknowledgements" in slots{slots.acknowledgements}
    if meta.at("funding",default:"")!=""{parbreak();meta.funding}
  }
  if slots.at("ai-use",default:none) not in (none,[],[ ]){
    heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the writing process]
    slots.at("ai-use")
  }
  if slots.bibliography not in (none,[],[ ]) or slots.at("bib_manual",default:none) not in (none,[],[ ]){
    heading(numbering:none)[References]
    if slots.bibliography not in (none,[],[ ]){render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:1em)}
    else{slots.at("bib_manual")}
  }
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):it=>{
      let n=context counter(heading).display("A.")
      block(width:100%,sticky:true,align(center,[Appendix #n #it.body]))
    }
    slots.appendix
  }
}
