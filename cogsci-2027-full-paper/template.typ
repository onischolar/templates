#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let a4=meta.at("a4",default:false)
  let s(k)=slots.at(k,default:[])
  let face=latin-serif
  let box-width=7in
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let names=people.map(units).flatten().dedup()
  let n(a)=units(a).map(u=>str(names.position(v=>u==v)+1)).join(",")
  let center-line(body,size,weight:"regular",gap:2pt)=block(width:100%,{
    set text(font:face,size:size,weight:weight,top-edge:.69em,bottom-edge:.22em)
    set par(first-line-indent:0pt,justify:false,leading:gap,spacing:gap)
    align(center,body)
  })
  let title-box()={
    center-line(meta.title,14pt,weight:"bold",gap:4pt)
    v(10pt)
    if blind{center-line([Anonymous CogSci submission],11pt,weight:"bold")}
    else if people.len()>0{
      let line=people.map(a=>{
        let email=a.at("email",default:"")
        let entry=[#a.name#if a.at("corresponding",default:false) and email!=""{[ (#email)]}#if n(a)!=""{super(n(a))}]
        if measure(text(entry,size:11pt,weight:"bold")).width < box-width{box(entry)}else{entry}
      }).join([, ],last:[ & ])
      center-line(line,11pt,weight:"bold",gap:4.1pt)
      if names.len()>0{v(2pt)}
      for (idx,u) in names.enumerate(){
        center-line([#super(str(idx + 1))#u],10pt,gap:5.1pt)
        if idx + 1 < names.len(){v(3.1pt)}
      }
    }
    v(24pt)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:if a4{"a4"}else{"us-letter"},columns:2,numbering:none,header:none,footer:none,
    margin:(top:1in,left:.75in,right:if a4{210mm-7.75in}else{.75in},
      bottom:if a4{297mm-10.25in}else{.75in}))
  set columns(gutter:.25in)
  set text(font:face,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:9pt,all:false),justify:true,leading:2pt,spacing:2pt)
  set heading(numbering:none)
  show heading:it=>{
    let d=it.level
    let size=(12pt,11pt,10pt,10pt).at(d - 1,default:10pt)
    let title=text(it.body,size:size,weight:"bold")
    if d>=3{
      [#title#h(1em)]
    }else{
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,sticky:true,above:if d==1{7pt}else{9pt},below:if d==1{3pt}else{2pt},
        align(if d==1{center}else{left},title))
    }
  }
  show regex("[!-~]{42,}"):it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  set list(indent:5pt,body-indent:5pt,spacing:1pt)
  set enum(indent:5pt,body-indent:5pt,spacing:1pt)
  set figure(gap:12pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(above:12pt,sticky:true)
  show figure.caption.where(position:bottom):set block(below:12pt)
  set table(stroke:none,inset:(x:6pt,y:2pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        table(columns:t.columns,align:(x,y)=>if x==0{left}else{center},table.header(table.hline(stroke:.45pt),..hd.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.45pt))
      }else{t}
    }
    f
  }
  set footnote.entry(separator:line(length:60pt,stroke:.4pt),gap:6.65pt,clearance:9pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  set math.equation(numbering:"(1)")
  let ht=measure(title-box(),width:box-width).height
  place(top,scope:"parent",float:true,clearance:0pt,
    block(width:100%,height:if ht <= 126pt{126pt}else{auto},title-box()))
  if s("abstract")!=[]{
    center-line([Abstract],10pt,weight:"bold")
    v(10pt)
    pad(x:9pt,{
      set text(size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:true,leading:1pt,spacing:1pt)
      s("abstract")
      if meta.keywords_list.len()>0{v(10pt);[#strong[Keywords:] #meta.keywords_list.join("; ")]}
    })
    parbreak()
  }
  let run(c)={
    let carry=false
    for x in (if c.has("children"){c.children}else{(c,)}) {
      if x.func()==heading and x.depth>=3{parbreak();v(9pt);x;carry=true}
      else if carry and x.func() in (parbreak,linebreak){}
      else{x;carry=false}
    }
  }
  run(slots.body)
  let ai=meta.at("ai_statement",default:"")
  if ai!=""{heading[Declaration of Generative AI Use];ai;parbreak()}
  if not blind and s("acknowledgements")!=[]{heading[Acknowledgments];s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading[References]
    render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:9pt)
  }
  if s("appendix")!=[]{heading[Appendix];run(s("appendix"))}
}
