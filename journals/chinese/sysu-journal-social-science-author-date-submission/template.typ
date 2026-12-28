#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let human=false
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let face=(..latin-serif,..zh-serif)
  let heads=zh-strong
  let abstract-font=zh-kai
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let leading=if human{6.2pt}else{5.5pt}
  let margin=(top:28mm,bottom:24mm,left:23.5mm,right:23.5mm)
  let centered(c,size:14pt,font:heads,weight:"bold")=align(center,block({
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let bio-row(key,value)=if value!=""{block(above:4pt,text([#strong(key)#value],size:10.5pt))}
  let bio()=page(paper:"a4",margin:28mm,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    centered([作者简介],size:16pt);v(8pt)
    centered(meta.title,size:12pt,font:face)
    v(9pt)
    let backgrounds=g("bios").split("
")
    for (i,a) in meta.authors.enumerate(){
      let columns=backgrounds.at(i,default:"").split("|")
      block(width:100%,above:8pt,below:10pt,{
        bio-row([姓名：],a.name)
        bio-row([性别：],columns.at(0,default:""))
        bio-row([出生年：],columns.at(1,default:""))
        bio-row([学位：],columns.at(2,default:""))
        bio-row([职称：],columns.at(3,default:""))
        bio-row([单位：],if columns.at(4,default:"")!=""{columns.at(4)}else{a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup().join("；")})
        bio-row([联系方式：],if columns.at(5,default:"")!=""{columns.at(5)}else{a.at("email",default:"")})
        bio-row([通讯地址：],columns.at(6,default:""))
        bio-row([邮政编码：],columns.at(7,default:""))
      })
    }
    if g("funding")!=""{v(8pt);bio-row([基金项目：],g("funding"))}
  })
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  set document(title:meta.title,author:names)
  if not blind and g("bio_only")==true{return bio()}
  let pg=context align(if calc.odd(here().page()){right}else{left},text(str(here().page()),font:face,size:9pt))
  set page(paper:"a4",margin:margin,header:none,footer:pg,footer-descent:6mm,numbering:none)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
  centered(meta.title,size:if human{21pt}else{20pt})
  if g("subtitle")!=""{v(5pt);centered(g("subtitle"),size:14pt,font:face,weight:"regular")}
  if g("title_en")!=""{v(8pt);centered(g("title_en"),size:12pt,font:latin-serif,weight:"regular")}
  let inset(c)=block(inset:(x:21pt),c)
  if "abstract" in slots{
    v(12pt);inset({
      set text(font:abstract-font,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
      [#h(2em)#text([摘　要：],font:heads,weight:"bold")#slots.abstract]
      if meta.keywords_list.len()>0{par([#h(2em)#text([关键词：],font:heads,weight:"bold")#meta.keywords_list.join("；")])}
    })
  }
  v(8pt)
  let num(..v)={
    let a=v.pos();let k=a.last()
    if a.len()==1{numbering("一",k)+"、"}
    else if a.len()==2{"（"+numbering("一",k)+"）"}
    else if a.len()==3{str(k)+"."}
    else{"（"+str(k)+"）"}
  }
  set heading(numbering:num)
  show heading:x=>{
    let n=if x.level==1{14pt}else if x.level==2{11pt}else{10.5pt}
    let f=if x.level==1{heads}else if x.level==2{abstract-font}else{face}
    let p=if x.numbering==none{[]}
      else{context [#counter(heading).display(x.numbering)#if x.level>2{h(.35em)}]}
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    block(width:100%,above:if x.level==1{13pt}else{7pt},below:if x.level==1{11pt}else{6pt},sticky:true,
      align(if x.level==1{center}else{left},[#if x.level>=2{h(2em)}#text([#p#x.body],font:f,weight:if x.level<=2{"bold"}else{"regular"},size:n)]))
  }
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let native-entry-targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show footnote.entry:it=>context{
    show link:l=>if human and l.dest in native-entry-targets{l.body}else{l}
    show emph:e=>if human{text(e.body,style:"normal")}else{e}
    let loc=it.note.location()
    block(breakable:true,[
      #link(loc,numbering(it.note.numbering, ..counter(footnote).at(it.note.location())))#h(.65em)#it.note.body
    ])
  }
  let flatten-note(x)={
    if human and x.func()==link and x.dest in native-entry-targets{flatten-note(x.body)}
    else if x.func()==footnote{flatten-note(x.body)}
    else if x.func()==[].func(){x.children.map(flatten-note).join()}
    else if x.func()==par{par(flatten-note(x.body))}
    else{x}
  }
  let has-note(x)={
    if x.func()==footnote{true}
    else if x.func()==[].func(){x.children.any(has-note)}
    else if x.func()==par{has-note(x.body)}
    else{false}
  }
  let once-note(x)={
    if x.func()==footnote{if human or has-note(x.body){footnote(flatten-note(x.body))}else{x}}
    else if x.func()==[].func(){x.children.map(once-note).join()}
    else if x.func()==par{par(once-note(x.body))}
    else{x}
  }
  let content-notes(x)={
    show link:l=>if human and l.dest in native-entry-targets{l.body}else{l}
    once-note(x)
  }
  set figure(gap:5pt)
  set figure.caption(separator:h(.85em))
  show figure.caption:set text(font:heads,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:3pt))
  show table:set text(size:8.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>context{
    let token=("sysu-jss-table-start",f.location());show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context{let anchor=query(metadata).find(x=>x.value==token);if anchor!=none and here().page()>anchor.location().page() and f.numbering!=none{
          centered([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],size:9pt,weight:"regular");v(4pt)
        }})
        table(columns:t.columns,table.header(cont,table.hline(stroke:1pt),..h.children,table.hline(stroke:.55pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  content-notes(slots.body)
  if not blind and "acknowledgements" in slots{
    block(above:7pt,{text([致谢：],weight:"bold");slots.acknowledgements})
  }
  if not human and slots.bibliography!=none and slots.bibliography!=[]{
    block(width:100%,above:11pt,below:5pt,sticky:true,text([参考文献],font:heads,size:10.5pt,weight:"bold"))
    show emph:e=>text(e.body,style:"normal")
    render-bib(slots.bibliography,size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:1em)
  }
  if "appendix" in slots{
    {
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        content-notes(run.join())
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
  if "abstract-en" in slots{
    v(10pt);set text(font:latin-serif,lang:"en",size:9pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    block(sticky:true,[#strong([Abstract:]) #slots.at("abstract-en")])
    if meta.keywords_en_list.len()>0{par([#strong([Keywords:]) #meta.keywords_en_list.join("; ")])}
  }
  if not blind and names.len()>0{bio()}
}
