#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use-statement": slots.at("ai-use-statement-blind", default: none))} else {slots}
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let series=[the 43#super[rd] Conference on Uncertainty in Artificial Intelligence]
  let width=486pt
  let first-frame=171pt
  let setup=(width:210mm,height:11in,margin:(x:(210mm - width)/2,top:64pt,bottom:62pt),header:none,numbering:none)
  let footer=context{
    let n=counter(page).get().at(0,default:1)
    if n==1 and blind{align(center,text(size:9pt,[#emph[Submitted to #series] (UAI 2027). #strong[To be used for reviewing only].]))}
    else if n > 1 and blind{align(center,text(size:10pt,str(n)))}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..setup,columns:2,footer:footer,footer-descent:21pt)
  set columns(gutter:18pt)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:6pt,first-line-indent:0pt)
  let sn(..ns)={let a=ns.pos();if a.len() in (1,2,3){numbering("1.1",..a)}else{[]}}
  set heading(numbering:sn)
  let up(c)={show regex("[a-z]+"):s=>upper(s.text);c}
  show heading:it=>context block(width:100%,sticky:true,above:if it.depth==4{8pt}else{13pt},below:if it.depth==4{8pt}else{7pt},{
    set par(justify:false,first-line-indent:0pt,leading:2pt)
    let n=counter(heading).at(it.location())
    let lab=if it.numbering!=none and it.depth < 4 and n.len() > 0{[#numbering(it.numbering,..n)#h(.9em)]}else{[]}
    text(weight:"bold",size:if it.depth==1{12pt}else{10pt},[#lab#if it.depth < 3{up(it.body)}else{it.body}])
  })
  set math.equation(numbering:"(1)",number-align:end)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:"algorithm"):f=>{
    set block(above:5pt,below:5pt)
    show line:h=>block(above:3pt,below:3pt,h)
    f
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  show link:l=>{
    show regex("\\S{30,}"):m=>m.text.clusters().chunks(8).map(cs=>cs.join()).join(sym.zws)
    l
  }
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
  let front={
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:100%,stroke:4pt)
    v(17pt)
    align(center,text(size:14.4pt,weight:"bold",meta.title))
    v(17pt)
    line(length:100%,stroke:1pt)
    if authors.len()>0{
      v(16pt)
      let group(a)=align(center,block(width:100%,{
        strong(a.name)
        let u=unit(a)
        if u!=""{linebreak();u}
        let address=a.at("email",default:"")
        if address!=""{linebreak();link("mailto:"+address,address)}
      }))
      for pair in authors.chunks(2){
        if pair.len()==1{group(pair.at(0))}else{grid(columns:(1fr,1fr),column-gutter:14pt,..pair.map(group))}
      }
    }
  }
  context{
    let m=measure(front,width:width).height
    if m>590pt{
      set page(..setup,columns:1,footer:footer,footer-descent:21pt)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,{
        front
        v(calc.max(first-frame - m,8pt))
      }))
    }
  }
  if "abstract" in slots{
    block(width:100%,breakable:true,below:15pt,pad(x:18pt,{
      align(center,text(size:12pt,weight:"bold")[Abstract])
      v(24pt)
      slots.abstract
    }))
  }
  slots.body
  // Unnumbered end sections retain the official small heading typography but are top-level PDF headings.
  let end-heading(title)={
    show heading:it=>block(width:100%,sticky:true,above:13pt,below:7pt,{
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      text(size:10pt,weight:"bold",it.body)
    })
    heading(level:1,numbering:none,title)
  }
  let tail=(("author-contributions",[Author Contributions]),("acknowledgements",[Acknowledgements]),("ai-use-statement",[AI Use Statement]))
  for (k,title) in tail{
    if k in slots and (not blind or k=="ai-use-statement"){
      end-heading(title)
      slots.at(k)
    }
  }
  if slots.bibliography not in (none,[],[ ]){
    end-heading([References])
    render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:5pt)
  }
  if "appendix" in slots{
    set page(..setup,columns:1,footer:footer,footer-descent:21pt)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    let c=slots.appendix
    let nodes=if c.has("children"){c.children}else{(c,)}
    if not nodes.any(x=>x.func()==heading and x.depth==1){heading[Technical Appendices]}
    c
  }
}
