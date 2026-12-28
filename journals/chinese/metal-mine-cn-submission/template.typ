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
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt,indent:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let grant=named and p(get("funding"))
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let frame=(paper:"a4",margin:(left:50.9pt,right:52pt,top:73pt,bottom:57pt),footer-descent:15%,numbering:none,footer:context{
    let n=counter(page).get().first()
    align(if calc.odd(n){right}else{left},text(font:zh-serif,size:9pt,[·#(n)·]))
  },header:context{
    let n=counter(page).get().first()
    if n==1 or calc.even(n){
      align(center,text(font:zh-serif,size:8.83pt,[金　　属　　矿　　山]))
      if n==1{align(center,text(font:latin-serif,size:8.83pt,[METAL MINE]))}
    }else{align(center,text(font:zh-serif,size:8.83pt,if named and au.len()>0{[#au.first().name#if au.len()>1{[等]}：#meta.title]}else{meta.title}))}
    line(length:100%,stroke:.764pt)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:21.16pt)
  set text(font:zh-serif,size:10.29pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.42pt,spacing:5.42pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  let front=block(width:100%,{
    v(32.1pt)
    row(meta.title,fs:19.7pt,pitch:26.2pt,where:center,font:zh-kai,below:20pt)
    if au.len()>0{row(au.map(a=>fmt(a)).join("　"),fs:12.73pt,pitch:18pt,where:center,font:zh-fangsong)}
    if units.len()>0{row([( #units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；") )],fs:8.83pt,pitch:15.3pt,where:center,font:zh-kai,below:10pt)}
    pad(x:21pt,{
      if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[摘　要　]#slot("abstract")],fs:8.83pt,pitch:14.28pt,font:zh-serif,indent:2em)}
      if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词　]#meta.keywords_list.join("　")],fs:8.83pt,pitch:14.28pt,font:zh-serif,indent:2em)}
      if ("clc","document_code","article_number").any(k=>p(get(k))){row([#if p(get("clc")){[#strong[中图分类号]　#get("clc")]}#if p(get("document_code")){[　　#strong[文献标志码]　#get("document_code")]}#if p(get("article_number")){[　　#strong[文章编号]　#get("article_number")]}],fs:8.83pt,pitch:15.7pt)}
      if p(get("doi")){row([#strong[DOI]　#get("doi")],fs:8.83pt,pitch:15.7pt)}
    })
    if p(get("title_en")){row(get("title_en"),fs:10.29pt,pitch:15.7pt,weight:"bold",where:center,font:latin-serif,above:10pt,below:7pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a,en:true)).join("　"),fs:10.29pt,pitch:14.6pt,where:center,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(text(style:"italic",[(#units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#trans(u)]).join([; #linebreak()]))]),fs:8.83pt,pitch:14pt,where:center,font:latin-serif,below:6pt)}
    pad(x:21pt,{
      if p(slot("abstract-en")){row([#strong[Abstract　] #slot("abstract-en")],fs:8.83pt,pitch:14.28pt,font:latin-serif,indent:2em)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords　] #meta.keywords_en_list.join(", ")],fs:8.83pt,pitch:14.28pt,font:latin-serif,indent:2em)}
    })
  })
  let notes=if named and (grant or p(get("first_bio")) or p(get("received_date")) or p(contact) or p(get("corresponding_bio"))){
    block(width:100%,{
      line(length:100%,stroke:.33pt)
      if p(get("received_date")){row([#strong[收稿日期]　#get("received_date")],fs:7.76pt,pitch:11.9pt)}
      if grant{row([#strong[基金项目]　#get("funding")],fs:7.76pt,pitch:11.9pt)}
      if p(get("first_bio")){row([#strong[作者简介]　#get("first_bio")],fs:7.76pt,pitch:11.9pt)}
      if p(get("corresponding_bio")) or p(contact){row([#strong[通信作者]　#if p(get("corresponding_bio")){get("corresponding_bio")}#if p(contact){[#if p(get("corresponding_bio")){[；]}#contact]}],fs:7.76pt,pitch:11.9pt)}
    })
  }else{[]}
  place(top,scope:"parent",float:true,clearance:8pt,front)
  if p(notes){place(bottom,scope:"parent",float:true,clearance:10pt,notes)}
  let body=slot("body")
  set heading(numbering:"1.1.1")
  show heading:set block(sticky:true,above:5.42pt,below:5.42pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.29pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-sans,size:11.84pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-sans,size:10.29pt,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  // Force the bridge to expose translated figure titles with the body, then render them under the actual image.
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:zh-sans,size:8.83pt,weight:"bold")
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.42pt,spacing:3.42pt)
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
        align(center,text(font:latin-serif,size:8.83pt,weight:"bold",eng))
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
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:8.83pt,weight:"bold",eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:2.5pt,y:2pt))
  show table:set text(size:7.76pt)
  show table:set par(first-line-indent:0pt,leading:3.42pt,spacing:3.42pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      let widths=if t.columns.all(x=>x==auto){t.columns.enumerate().map(((i,c))=>if i==0{1.3fr}else{1fr})}else{t.columns}
      table(columns:widths,align:t.align,table.header(table.hline(stroke:.764pt),..h.children,table.hline(stroke:.327pt)),..t.children.slice(1),table.hline(stroke:.764pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let main={
  body
  if p(slot("appendix")){
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  }
  let back={
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(width:100%,sticky:true,above:10pt,below:8pt,align(center,text(font:zh-sans,size:8.83pt,weight:"bold")[参　考　文　献]))
    let edits(k)={
      let values=(:)
      if p(get(k)){for ln in get(k).split("\n"){let q=ln.split("=");if q.len()>1 and q.first()!=""{values.insert(q.first(),q.slice(1).join("="))}}}
      values
    }
    let tr=edits("translated_refs");let edited=edits("references_edited")
    set text(size:7.76pt)
    set par(first-line-indent:0pt,leading:5.44pt,spacing:5.44pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual", default: none)
      for e in slots.bib_entries{
        grid(columns:(2.8em,1fr),column-gutter:.4em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            [#par(if p(edited.at(e.key,default:none)){edited.at(e.key)}else{e.body})#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }else{render-bib(slots.bibliography,size:7.76pt,leading:5.44pt,entry-spacing:5.44pt)}
  }
  }
  main
  back
}
