#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use-statement": slots.at("ai-use-statement-blind", default: none))} else {slots}
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let short-title=meta.at("short_title",default:"")
  let short-authors=if blind{""}else{meta.at("short_authors",default:"")}
  let brief(v)=if v.clusters().len()>83{v.clusters().slice(0,80).join()+"…"}else{v}
  let header=context{
    let page=counter(page).get().at(0,default:1)
    if page>1{
      let running=if blind{"Manuscript under review by AISTATS 2027"}else if calc.even(page){
        if short-title==""{meta.title}else{short-title}
      }else{if short-authors==""{authors.map(a=>a.name).join(", ")}else{short-authors}}
      align(center,text(size:9pt,weight:"bold",brief(running)))
      v(2pt)
      line(length:100%,stroke:.5pt)
    }
  }
  let width=486pt
  let first-frame=130pt
  let setup=(paper:"us-letter",margin:(x:63pt,top:72pt,bottom:51pt),header:header,header-ascent:13pt,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..setup,columns:2)
  set columns(gutter:18pt)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:6pt,first-line-indent:0pt)
  let sn(..ns)={let a=ns.pos();if a.len() in (1,2,3){numbering("1.1",..a)}else{[]}}
  set heading(numbering:sn)
  let up(c)={show regex("[a-z]+"):s=>upper(s.text);c}
  show heading:it=>context {
    let n=counter(heading).at(it.location())
    let lab=if it.numbering!=none and it.depth < 4 and n.len() > 0{[#numbering(it.numbering,..n)#h(.9em)]}else{[]}
    if it.depth==4{strong(it.body);h(.45em)}
    else{block(width:100%,sticky:true,above:if it.depth==1{13pt}else{9pt},below:6pt,{
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      text(weight:"bold",size:if it.depth==1{12pt}else{10pt},[#lab#if it.depth==1 and it.numbering!=none{up(it.body)}else{it.body}])
    })}
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let run(c)={
    let skip=false
    for x in nodes(c){
      if x.func()==heading and x.depth==4{parbreak();x;skip=true}
      else if skip and (x.func()==parbreak or x.func()==linebreak){none}
      else{x;skip=false}
    }
  }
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
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
  let front={
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:100%,stroke:4pt)
    v(17pt)
    align(center,text(size:14.4pt,weight:"bold",meta.title))
    v(17pt)
    line(length:100%,stroke:1pt)
    if blind{
      v(31pt)
      align(center,strong[Anonymous Author])
      align(center,[Anonymous Institution])
    }else if authors.len()>0{
      v(26pt)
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
  if blind{
    place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:234pt,{
      set text(size:9pt)
      set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:0pt)
      line(length:57.6pt,stroke:.5pt)
      v(2pt)
      [Preliminary work. Under review by AISTATS 2027. Do not distribute.]
    }))
  }
  context{
    let m=measure(front,width:width).height
    if m>590pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,{
        front
        v(calc.max(first-frame - m,8pt))
      }))
    }
  }
  if "abstract" in slots{
    block(width:100%,breakable:true,below:15pt,pad(x:20pt,{
      align(center,text(size:12pt,weight:"bold")[Abstract])
      v(7pt)
      slots.abstract
    }))
  }
  run(slots.body)
  // Unnumbered end sections retain the official small heading typography but are top-level PDF headings.
  let end-heading(title)={
    show heading:it=>block(width:100%,sticky:true,above:9pt,below:6pt,{
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      text(size:10pt,weight:"bold",it.body)
    })
    heading(level:1,numbering:none,title)
  }
  let tail=(("acknowledgements",[Acknowledgments]),("ai-use-statement",[AI Use Statement]))
  for (k,title) in tail{
    if k=="ai-use-statement" or (k in slots and not blind){
      end-heading(title)
      slots.at(k,default:none)
    }
  }
  if slots.bibliography not in (none,[]){
    end-heading([References])
    render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:5pt)
  }
  if "reproducibility-checklist" in slots{
    heading(numbering:none)[Checklist]
    slots.at("reproducibility-checklist")
  }
  if "appendix" in slots{
    set page(..setup,columns:if meta.at("appendix_single_column",default:false){1}else{2})
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    let c=slots.appendix
    if not nodes(c).any(x=>x.func()==heading and x.depth==1){heading[Appendix]}
    run(c)
  }
}
