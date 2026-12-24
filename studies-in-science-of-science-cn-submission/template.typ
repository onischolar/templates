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
  let size=12pt
  let pitch=18pt
  let lead=pitch - size
  let width=210mm - 180pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center+bottom,footer-descent:8pt)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      align(where,c)
    })
  }
  let hnum(..n)={
    let a=n.pos()
    if a.len()<=2{a.map(str).join(".")}else if a.len()==3{[（#a.last()）]}else{[#a.last().]}
  }
  set heading(numbering:hnum)
  show heading:h=>context block(width:100%,sticky:true,above:lead,below:lead,{
    set text(font:if h.level==3{zh-kai+latin-serif}else{face},size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    align(left,[#if h.numbering!=none{[#hnum(..counter(heading).at(h.location()))　]}#h.body])
  })
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt,clearance:10pt,separator:line(length:100pt,stroke:.4pt))
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,fs:15pt,font:zh-sans,weight:"bold",where:center,gap:10pt)
  if authors.len()>0{
    let all-units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().dedup().filter(x=>x not in (none,""))
    let names=authors.map(a=>{
      let idx=a.affiliation_list.map(u=>all-units.position(v=>v==u.name)).filter(i=>i!=none).dedup()
      [#a.name#if all-units.len()>1 and idx.len()>0{super(idx.map(i=>str(i+1)).join(","))}]
    })
    let corr=if g("corresponding_author") not in (none,""){authors.find(a=>a.name==g("corresponding_author"))}else{authors.first()}
    let cname=if g("corresponding_author") not in (none,""){g("corresponding_author")}else{authors.first().name}
    let email=if g("corresponding_email") not in (none,""){g("corresponding_email")}else if corr!=none{corr.at("email",default:"")}else{""}
    let note={
      if g("funding") not in (none,""){[基金项目：#g("funding")];parbreak()}
      if g("author_bio") not in (none,""){[作者简介：#g("author_bio")];parbreak()}
      [通讯作者：#cname#if email not in (none,""){[，E-mail: #email]}]
    }
    row([#names.join([，])#footnote(numbering:"*",note)],where:center)
    counter(footnote).update(0)
    if all-units.len()>0{
      row(all-units.enumerate().map(((i,u))=>if all-units.len()>1{[#(i+1). #u]}else{[#u]}).join([；]),where:center)
    }
  }
  pad(x:20pt,{
    if has("abstract"){row([#strong[摘要：]#s("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
    if g("classification") not in (none,""){row([#strong[中图分类号：]#g("classification")])}
  })
  v(pitch)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.7em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let translated(extra,no,supp)={
    show block.where(above:.35em):b=>if b.body.func()==align{[]}else{
      block(width:100%,sticky:supp=="Table",above:3pt,below:0pt,align(center,{
        set text(font:latin-serif,weight:"bold",size:12pt,top-edge:12pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
        [#supp #no #h(.7em)#b.body]
      }))
    }
    extra
  }
  let source-note(extra)={
    show block.where(above:.35em):b=>if b.body.func()==align{
      block(width:100%,above:3pt,below:0pt,align(left,{
        set text(font:face,weight:"regular",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        b.body.body
      }))
    }else{[]}
    extra
  }
  show figure.where(kind:image):f=>context{
    let no=counter(figure.where(kind:image)).at(f.location()).first()
    show block.where(above:.35em):b=>if b.body.func()==align{
      block(width:100%,above:3pt,below:0pt,align(left,{
        set text(font:face,size:10.5pt,weight:"regular")
        set par(first-line-indent:0pt,leading:5pt)
        b.body.body
      }))
    }else{
      block(width:100%,above:3pt,below:0pt,align(center,{
        set text(font:latin-serif,size:12pt,weight:"bold")
        set par(first-line-indent:0pt,leading:6pt)
        [Figure #no #h(.7em)#b.body]
      }))
    }
    show grid:gr=>{
      show block.where(above:.35em):b=>block(width:100%,above:3pt,below:0pt,align(center,{
        set text(font:face,size:10.5pt,weight:"regular")
        set par(first-line-indent:0pt,leading:5pt)
        b.body
      }))
      gr
    }
    f
  }
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.25pt}))
    show table:set text(size:12pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=width
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("sss-table-start-"+str(no))
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      args.insert("stroke",none)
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
        let next=pos.page>first.page
        if next{block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(left,text(font:face,size:10.5pt)[续表 #no])))}
      })
      let newt=if head.func()==table.header{
        table(..args,table.header(repeat:true,title,table.hline(stroke:.5pt),..head.children,table.hline(stroke:.25pt)),..cells.slice(1),table.hline(stroke:.5pt))
      }else{table(..args,..cells)}
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        let extra=bits.slice(1).join()
        translated(extra,no,"Table")
        v(5pt,weak:true)
        newt
        source-note(extra)
      })
      content
    }
  }
  s("body")
  if has("appendix"){heading(numbering:none)[附录];set heading(numbering:none);s("appendix")}
  if not blind and has("acknowledgements"){row([致谢：#s("acknowledgements")])}
  if slots.bib_entries.len()>0 or has("bibliography"){
    row([参考文献],weight:"bold",gap:lead)
    set par(justify:false)
    render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)
  }
  if g("title_en") not in (none,"") or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    if g("title_en") not in (none,""){row(g("title_en"),fs:15pt,font:latin-serif,weight:"bold",where:center,gap:10pt)}
    if authors.len()>0{
      let units=authors.map(a=>a.affiliation_list).flatten()
      let cn=units.map(u=>u.name).filter(x=>x not in (none,"")).dedup()
      let en=authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>{
        let idx=a.affiliation_list.map(u=>cn.position(v=>v==u.name)).filter(i=>i!=none).dedup()
        [#a.name_en#if cn.len()>1 and idx.len()>0{super(idx.map(i=>str(i+1)).join(","))}]
      })
      if en.len()>0{row(en.join([, ]),font:latin-serif,where:center)}
      let us=cn.enumerate().map(((i,n))=>{
        let u=units.find(v=>v.name==n and v.at("name_en",default:"") not in (none,""))
        if u==none{[]}else if cn.len()>1{[#(i+1). #u.name_en]}else{[#u.name_en]}
      }).filter(x=>x!=[])
      if us.len()>0{row(us.join([; ]),font:latin-serif,where:center)}
    }
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
