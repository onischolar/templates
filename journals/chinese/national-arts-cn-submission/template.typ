#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=18.8pt
  let lead=pitch - size
  let width=464.8pt
  let gutter=19.8pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,stick:false)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,sticky:stick,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      align(where,c)
    })
  }
  let field(label,c,lab:4em)=if c not in (none,[], ""){
    block(width:100%,above:5pt,below:5pt,{
      set text(font:zh-kai+latin-serif,size:9.9pt,top-edge:9.9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:true)
      grid(columns:(lab,1fr),column-gutter:0pt,align:left+top,text(font:zh-sans,size:9.1pt,label),c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let header=context{
    counter(footnote).update(0)
    set text(font:zh-sans,size:9.1pt)
    let running=if calc.rem(counter(page).get().first(),2)==1{meta.title}else{[民族艺术　投稿稿]}
    align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},if measure(running,width:width).height<=12pt{running}else{[民族艺术　投稿稿]})
    line(length:100%,stroke:.4pt)
  }
  let footer=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:10.5pt,counter(page).display()))
  let frame=(width:213mm,height:291mm,margin:(x:69.5pt,top:80pt,bottom:52pt),header:header,header-ascent:16pt,footer:footer,footer-descent:16pt,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(gap:5pt,clearance:12pt,separator:line(length:60pt,stroke:.4pt),indent:0pt)
  show footnote.entry:set text(font:face,size:8.9pt,top-edge:8.9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt)
  let targets=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if l.dest in targets{l.body}else{l}
  let flatten(b)=if b.func()==footnote{flatten(b.body)}else if b.func()==link and b.dest in targets{flatten(b.body)}else if b.func()==[].func(){b.children.map(flatten).join()}else if b.func()==par{par(flatten(b.body))}else{b}
  let notes(b)=if b.func()==footnote{footnote(flatten(b.body))}else if b.func()==[].func(){b.children.map(notes).join()}else if b.func()==par{par(notes(b.body))}else{b}
  let front=block(width:100%,{
    row(meta.title,fs:18.4pt,font:zh-sans,weight:"bold",where:center,gap:8pt,stick:true)
    if g("subtitle") not in (none,""){row([——#g("subtitle")],fs:13pt,font:zh-sans,where:center,gap:6pt,stick:true)}
    if authors.len()>0{row([●#h(.25em)#authors.map(a=>a.name).join("　")],fs:10.5pt,font:zh-sans,where:right,gap:12pt)}
    if has("abstract"){field([摘　要：],s("abstract"))}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
    if g("classification") not in (none,""){field([中图分类号：],g("classification"),lab:6em)}
    if not blind{
      if authors.len()>0{
        let names=authors.map(a=>{
          let units=a.affiliation_list.map(u=>u.name).filter(x=>x not in (none,"")).dedup()
          [#a.name#if units.len()>0{[，#units.join("、")]}#if a.at("email",default:"") not in (none,""){[，#a.email]}]
        })
        field([作　者：],names.join(linebreak()))
      }
      if g("author_bio") not in (none,""){field([作者简介：],g("author_bio"),lab:5em)}
      if g("funding") not in (none,""){field([※基金项目：],g("funding"),lab:6em)}
    }
  })
  let hnum(..n)={
    let a=n.pos()
    if a.len()==1{[#numbering("一",a.last())、]}else if a.len()==2{[（#numbering("一",a.last())）]}else if a.len()==3{[#a.last(). ]}else{[（#a.last()）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context block(width:100%,above:lead,below:lead,sticky:true,{
    set text(font:if h.level<=2{zh-sans}else{face},size:size,weight:if h.level<=2{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    align(if h.level==1{center}else{left},[#if h.numbering!=none{hnum(..counter(heading).at(h.location()))}#h.body])
  })
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9.5pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:.4pt)
    show table:set text(size:9.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter)/2}
      let same=t.columns.all(x=>x==auto)
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("na-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      args.insert("stroke",.4pt)
      let raw-align=args.at("align",default:(auto,)*t.columns.len())
      args.insert("align",(i,j)=>{
        if head.func()==table.header and j==1{center+top}
        else{
          let a=if raw-align in (auto,left,right,center,left+top,right+top,center+top){raw-align}else{raw-align.at(i,default:auto)}
          if a==auto{left+top}else if a in (left,right,center){a+top}else{a}
        }
      })
      if same{args.insert("columns",(1fr,)*t.columns.len())}
      let title=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,fill:none,context{
        let pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let next=pos.page>first.page or (page.columns>1 and f.scope!="parent" and pos.x>first.x+50pt)
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:face,size:9.5pt)[续表 #no])))}
      })
      let newt=if head.func()==table.header{
        table(..args,table.header(repeat:true,title,..head.children),..cells.slice(1),table.hline(stroke:.5pt))
      }else{table(..args,..cells)}
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        newt
        bits.slice(1).join()
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:pitch,content)}else{content}
    }
  }
  let main()={
  notes(s("body"))
  if has("appendix"){heading(numbering:none)[附录];set heading(numbering:none);notes(s("appendix"))}
  if not blind{
    if has("acknowledgements"){row([致谢：#s("acknowledgements")])}
    if g("contact") not in (none,""){row([联系方式：#g("contact")],fs:9.9pt)}
  }
  let manual=(slots.at("bib_manual", default: none))
  if manual not in (none,[],[ ]){heading(numbering:none)[参考资料];render-bib(manual,size:8.9pt,leading:5.2pt,entry-spacing:5.2pt)}
  if g("title_en") not in (none,"") or has("abstract-en") or meta.keywords_en_list.len()>0{
    if g("title_en") not in (none,""){row(g("title_en"),fs:12pt,font:latin-serif,weight:"bold",where:center,stick:true)}
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],fs:9.9pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9.9pt,font:latin-serif)}
  }
  }
  // Native page columns keep each ordinary note on its actual reference page.
  // A columns() element yields full-width notes but can defer short notes a
  // page and collide with restarted circled numbers on multi-page manuscripts.
  context{
    if query(footnote).len()>0 or measure(front,width:width).height>510pt{
      set page(..frame,columns:1)
      front
    }else{
      place(top,scope:"parent",float:true,clearance:18pt,front)
    }
  }
  main()
}
