#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let fmt(a,en:false)={
    let name=if en{let parts=a.name_en.split(" ");if parts.len()>1 {upper(parts.first())+" "+parts.slice(1).join(" ")}else{a.name_en}}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let grant=named and p(get("funding"))
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:70.9pt,top:51.05pt,bottom:52.4pt),numbering:"1",number-align:center+bottom,footer-descent:35%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let front=block(width:100%,{
    row(meta.title,fs:14pt,pitch:21pt,where:center,font:zh-sans,weight:"regular",below:12pt)
    if au.len()>0{row(au.map(a=>fmt(a)).join("，"),fs:9pt,pitch:13.5pt,where:center,font:zh-serif)}
    if units.len()>0{row([( #units.enumerate().map(((i,u))=>[#(i+1). #u]).join("；") )],fs:9pt,pitch:13.5pt,where:center,font:zh-serif,below:8pt)}
    pad(x:0pt,{
      if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[摘 要：]#slot("abstract")],fs:9pt,pitch:13.5pt,font:zh-serif)}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:13.5pt,font:zh-serif)}
      if p(get("clc")) or p(get("document_code")) or p(get("doi")){row([#if p(get("clc")){[#text(font:zh-sans)[中图分类号：]#get("clc")]}#if p(get("document_code")){[#if p(get("clc")){[　　]}#text(font:zh-sans)[文献标识码：]#get("document_code")]}#if p(get("doi")){[　　DOI编号：#get("doi")]}])}
    })

  })
  let notes=if named and (grant or p(get("received_date")) or p(get("revised_date")) or p(get("first_bio")) or p(get("corresponding_bio")) or p(contact)){
    block(width:100%,{
      if p(get("received_date")) or p(get("revised_date")){
        row([#if p(get("received_date")){[#strong[收稿日期：]#get("received_date")]}#if p(get("revised_date")){[#if p(get("received_date")){[；]}#strong[修回日期：]#get("revised_date")]}],fs:9pt,pitch:13.5pt)
      }
      if grant{row([#strong[资助项目：]#get("funding")],fs:9pt,pitch:13.5pt)}
      for (k, lab) in (("first_bio","作者简介"),("corresponding_bio","*通讯作者")){if p(get(k)){row([#strong[#(lab + "：")]#get(k)],fs:9pt,pitch:13.5pt)}}
      if p(contact){row([#strong[通讯作者：]#contact],fs:9pt,pitch:13.5pt)}
    })
  }else{[]}
  front
  if p(notes){footnote(numbering:_=>[],notes);counter(footnote).update(0)}
  v(8pt)
  let body=slot("body")
  set heading(numbering:"1.1.1")
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  // Force the bridge to expose translated figure titles with the body, then render them under the actual image.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:9pt,font:zh-sans,weight:"regular")
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2 {f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let b=block(width:100%,breakable:block.breakable,above:10pt,below:10pt,{
        align(center,panel);v(4pt);f.caption
        align(center,text(font:latin-serif,size:9pt,eng))
        note
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,b)}else{b}
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:9pt,eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:2.5pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      let widths=if t.columns.all(x=>x==auto){t.columns.enumerate().map(((i,c))=>if i==0{2fr}else{1fr})}else{t.columns}
      table(columns:widths,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let run-in(body)={
    let seq=body.fields().at("children",default:(body,))
    let i=0
    while i < seq.len(){
      let x=seq.at(i)
      if x.func()==heading and x.depth in (2,3){
        let j=i + 1
        while j < seq.len() and seq.at(j).func() in (parbreak,[ ].func(),metadata){j += 1}
        let t=seq.at(j,default:none)
        if t==none or t.func() in (heading,figure,list,enum,block,math.equation){x;i += 1}
        else {
          let end=j
          while end < seq.len() and not (seq.at(end).func() in (parbreak,heading,figure,list,enum,block,math.equation)){end += 1}
          box(width:0pt,height:0pt,hide(x))
          for anchor in seq.slice(i + 1,j).filter(z=>z.func()==metadata){anchor}
          context par(first-line-indent:0pt,[#numbering("1.1.1",..counter(heading).get())#h(.6em)#x.body#h(2em)#seq.slice(j,end).join()])
          i=end
        }
      }else{x;i += 1}
    }
  }
  let main={
  run-in(body)
  if p(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  if named and p(slot("acknowledgements")){row([#text(font:zh-sans)[致 谢：]#slot("acknowledgements")],fs:9pt,pitch:13.5pt,above:8pt)}
  }
  let back={
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(left,text(font:zh-sans,size:10.5pt,weight:"bold")[参考文献：]))
    render-bib(slots.bibliography,size:9pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)
  }
  }
  main
  back
  let english={
    if p(get("title_en")){row(get("title_en"),fs:10.5pt,pitch:15.75pt,weight:"bold",where:center,font:latin-serif,above:10pt,below:12pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a,en:true)).join(", "),fs:10.5pt,pitch:15.75pt,where:center,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[(#if units.len()>1{[#(i+1). ]}#trans(u))]).join(linebreak()),fs:10.5pt,pitch:15.75pt,where:center,font:latin-serif,below:9pt)}
    if p(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],fs:10.5pt,pitch:15.75pt,font:latin-serif,above:9pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.75pt,font:latin-serif,above:6pt)}

  }
  if p(english){v(8pt);english}
}
