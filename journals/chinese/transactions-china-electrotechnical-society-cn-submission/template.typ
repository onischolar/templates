#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let fang=zh-fangsong
  let kai=zh-kai
  let width=487.58pt
  let proof=m("editor_layout")==true and not blind
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  let header=context if proof{
    let i=here().page()
    let volume=m("volume")
    let year=m("year")
    let who=people.at(0,default:(:)).at("name",default:"")
    let title=if m("running_title")!=""{m("running_title")}else{meta.title}
    set par(first-line-indent:0pt,leading:2pt)
    if i==1{
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),text(size:8pt)[#if year!=""{[#year 年]}#if volume!=""{linebreak();[第#volume 卷]}],
        align(center,[#text(font:hei,size:12pt)[电工技术学报]#linebreak()#text(size:9pt)[TRANSACTIONS OF CHINA ELECTROTECHNICAL SOCIETY]]),
        text(size:8pt)[#if volume!=""{[Vol. #volume]}])
    }else if calc.even(i){
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),[],text(size:8pt)[电工技术学报],if year!=""{text(size:8pt)[#year 年]}else{[]})
    }else{
      grid(columns:(1fr,4fr),align:(left,center),if volume!=""{text(size:8pt)[第#volume 卷]}else{[]},
        text(size:8pt)[#who#if people.len()>1{[ 等]}　#title])
    }
    line(length:100%,stroke:.4pt)
  }
  set page(paper:"a4",margin:(x:53.85pt,top:96.4pt,bottom:53.85pt),columns:2,header:header,header-ascent:12pt,footer:none,numbering:none)
  set columns(gutter:20.45pt)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let units(a,key)=a.affiliation_list.filter(u=>u.name!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let centerline(c,font:song,size:10.5pt,leading:3pt)=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      centerline(valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if all.len()>1 and nums.len()>0{super(nums.join(", "))}]
      }).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},size:14pt)
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){[#if all.len()>1{[#(i+1). ]}#value]}
      }).filter(x=>x!=none)
      if rows.len()>0{v(3pt);centerline([(#rows.join(if english{"; "}else{"；"}))],font:if english{latin-serif}else{fang},size:10.5pt)}
    }
  }
  let item(lead,c,english:false)=pad(x:21.2pt,block(width:100%,above:3pt,below:0pt,{
    set text(font:if english{latin-serif}else{fang},size:9pt,top-edge:9pt)
    set par(first-line-indent:(amount:19.6pt,all:false),leading:6.6pt,spacing:6.6pt)
    [#text(font:if english{latin-serif}else{hei},weight:"bold",lead)#c]
  }))
  let front()={
    if proof and m("doi")!=""{block(text(font:latin-serif,size:9pt)[DOI:#m("doi")])}
    v(15.6pt)
    pad(x:31.8pt,centerline(text(weight:"bold",meta.title),font:hei,size:24pt,leading:6pt))
    v(7.8pt)
    if people.len()>0{author-lines()}
    if s("abstract")!=[]{v(8pt);item([摘要　],s("abstract"))}
    if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("　"))}
    if m("clc")!=""{item([中图分类号：],m("clc"))}
    if m("title_en")!=""{v(9pt);pad(x:21.2pt,centerline(text(weight:"bold",m("title_en")),font:latin-serif,size:14pt,leading:6pt))}
    if people.any(a=>a.at("name_en",default:"")!=""){v(4pt);author-lines(english:true)}
    if s("abstract-en")!=[]{v(8pt);item([Abstract　],s("abstract-en"),english:true)}
    if meta.keywords_en_list.len()>0{item([keywords: ],meta.keywords_en_list.join(", "),english:true)}
    v(9pt)
  }
  let notes=if blind{()}else{
    (
      if s("funding")!=[]{s("funding")},
      if proof and m("received")!=""{[收稿日期#m("received")]},
      if proof and m("revised")!=""{[改稿日期#m("revised")]},
    ).filter(x=>x!=none)
  }
  context if measure(front(),width:width).height<=500pt{
    place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front()))
  }else{
    set page(columns:1)
    front()
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:6pt,block(width:100%,{
      set text(size:7.5pt,top-edge:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      line(length:38mm,stroke:.4pt)
      notes.join([。])
    }))
  }
  let nodes=slots.body.at("children",default:(slots.body,))
  let first=nodes.find(x=>x.func()==heading and x.depth==1)
  let zero=first!=none and repr(first.body).match(regex("引\\s*言|前\\s*言|绪论|[Ii]ntroduction"))!=none
  set heading(numbering:(..xs)=>{
    let ns=xs.pos()
    (str(ns.first()-(if zero{1}else{0})),..ns.slice(1).map(str)).join(".")
  })
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set text(font:hei,size:12pt,top-edge:12pt,weight:"regular")
  show heading.where(level:2):set text(font:hei,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:song,size:10.5pt,weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:hei,size:9pt,weight:"bold")
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:song,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):c=>block(sticky:true,text(c,font:hei,weight:"bold"))
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):x=>if x.body.func()==align{x}else{
        context centerline([Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #x.body],font:latin-serif,size:9pt)
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cap=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context centerline([Tab.#f.caption.counter.display(f.caption.numbering) #it.body],font:latin-serif,size:9pt)
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(cap,table.hline(stroke:.6pt),..hdr.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.6pt))
      }else{t}
    }
    f
  }
  slots.body
  if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    block(sticky:true,above:9pt,below:4pt,align(center,text(font:hei,size:12pt)[参考文献]))
    render-bib((slots.at("bib_manual", default: none)), size:9pt, leading:4pt, entry-spacing:4pt)
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if s("appendix")!=[]{
    let suffix=s("appendix")
    let children=suffix.at("children",default:(suffix,))
    let ap(c)=block(width:100%,sticky:true,above:9pt,below:6pt,align(center,text(font:hei,size:12pt,c)))
    if not children.any(x=>x.func()==heading and x.depth==1){ap([附录])}
    show heading.where(level:1):h=>ap(if repr(h.body).match(regex("附录"))!=none{h.body}else{[附录　#h.body]})
    set heading(numbering:none)
    set text(font:song,size:9pt,top-edge:9pt)
    set par(first-line-indent:(amount:18pt,all:true),leading:5pt,spacing:5pt)
    suffix
  }
  let one=people.at(0,default:(:))
  let contact=people.find(a=>a.at("corresponding",default:false)==true)
  let second=people.at(1,default:(:))
  let selected=(one,if contact==one{second}else{contact}).filter(a=>a not in (none,(:))).dedup()
  let bios=selected.filter(a=>a.at("biography",default:"")!="" or a.at("email",default:"")!="")
  if not blind and (s("author-bio")!=[] or bios.len()>0){
    block(above:7pt,{
      set text(size:7.5pt,top-edge:7.5pt)
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
      block(sticky:true,text(font:hei,weight:"bold",size:9pt)[作者简介])
      if s("author-bio")!=[]{s("author-bio")}
      else{
        for a in bios{
          [#text(font:kai,weight:"bold",a.name)#if a.at("biography",default:"")!=""{[，#a.biography]}#if a.at("email",default:"")!=""{[，E-mail: #link("mailto:"+a.email)]}]
          parbreak()
        }
      }
    })
  }
}
