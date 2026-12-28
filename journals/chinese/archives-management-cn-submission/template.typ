#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let a=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let ok(v)=v not in (none,[], "")
  let cn=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let dual=g("layout")!="single"
  let w=210mm
  let margin=20mm
  let col=(w - 2*margin - 16pt)/2
  let body-width=if dual{col}else{w - 2*margin}
  let row(c,fs:10pt,pitch:13.5pt,font:cn,weight:"regular",at:left,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let names=a.map(x=>x.name).filter(ok).join("　")
  let units=a.map(x=>x.affiliation_list).flatten().map(u=>u.name).filter(ok).dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(width:w,height:266mm,margin:(x:margin,top:21mm,bottom:18mm),columns:if dual{2}else{1},header:none,numbering:"1",number-align:right)
  set columns(gutter:16pt)
  set text(font:cn,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:cn,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let front=block(width:100%,{
    row(meta.title,fs:22pt,pitch:28pt,font:hei,below:8pt)
    if a.len()>0{row(names,fs:10pt,pitch:15pt,below:18pt)}
    if ok(s("abstract")){row([#text(font:hei,weight:"bold")[摘　要：]#s("abstract")],fs:8.5pt,pitch:11.5pt)}
    if meta.keywords_list.len()>0{row([#text(font:hei,weight:"bold")[关键词：]#meta.keywords_list.join("　")],fs:8.5pt,pitch:11.5pt)}
    if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],fs:8.5pt,pitch:11.5pt,font:latin-sans.slice(0, 3) + zh-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:8.5pt,pitch:11.5pt,font:latin-sans.slice(0, 3) + zh-serif)}
    v(16pt)
  })
  context{
    if dual{
      if measure(front,width:w - 2*margin).height > 205mm {set page(columns:1);front}
      else{place(top,scope:"parent",float:true,clearance:1pt,front)}
    }else{front}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:hei,size:10pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading:set block(sticky:true,above:3.5pt,below:3.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.35em))
  show figure.caption:set text(font:cn,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):set block(above:13.5pt,below:13.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.4pt,align:left+top,inset:(x:2pt,y:2pt))
  show table.cell:set text(font:cn,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    let head=if t.func()==table{t.children.at(0,default:none)}else{none}
    if head==none or head.func()!=table.header or f.caption==none{f}else{
      let token=("archives-management-table",f.location())
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let caption-row=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,context{
        let anchor=query(metadata).find(x=>x.value==token)
        let carry=anchor!=none and (here().page()>anchor.location().page() or (dual and f.scope!="parent" and here().position().x > w/2 and anchor.location().position().x < w/2))
        if carry{block(width:100%,above:0pt,below:0pt,{align(center,text(size:8.5pt)[表#no（续）]);v(5pt)})}
      })
      let rendered={
        block(width:100%,sticky:true,above:13.5pt,below:f.gap,{metadata(token);f.caption})
        align(center,{
          show block:set block(breakable:true)
          table(columns:t.columns,inset:t.at("inset",default:(x:2pt,y:2pt)),align:t.at("align",default:left+top),stroke:.4pt,
            table.header(caption-row,table.hline(stroke:.4pt),..head.children),..t.children.slice(1))
        })
        bits.slice(1).join()
        v(13.5pt)
      }
      if dual and f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:4pt,block(width:100%,breakable:false,rendered))
      }else{rendered}
    }
  }
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if ok(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not blind and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],at:left,above:5pt)}
  if not blind and ok(g("funding")){row([#strong[基金项目：]#g("funding")],fs:8.5pt,pitch:12pt,at:left,above:6pt)}
  if slots.bib_entries.len()>0 or s("bibliography") not in (none,[],[ ]){
    block(width:100%,fill:luma(94%),inset:6pt,breakable:true,above:7pt,{
      block(sticky:true,below:4pt,row([注释与参考文献：],fs:9pt,pitch:12pt,font:hei,weight:"bold"))
      let manual=slots.at("bib_manual",default:none)
      if manual not in (none,[],[ ]){render-bib(manual,size:8pt,leading:3.5pt,entry-spacing:3.5pt,hanging-indent:15pt)}
      if slots.bib_entries.len()>0{set text(font:cn,size:8pt);oni-bib-default(entries:slots.bib_entries,leading:3.5pt,entry-spacing:3.5pt)}
    })
  }
  if not blind{
    if units.len()>0{
      let unitrows=a.map(x=>{
        let us=x.affiliation_list.map(u=>u.name).filter(ok).dedup()
        if us.len()>0{[#x.name：#us.join("；")]}
      }).filter(ok)
      row([（作者单位：#if units.len()==1{units.first()}else{unitrows.join("；")}）],fs:8.5pt,pitch:12pt,at:left,above:5pt)
    }
    if ok(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:8.5pt,pitch:12pt,at:left,above:4pt)}
    if ok(g("contact")){row([#strong[联系方式：]#g("contact")],fs:8.5pt,pitch:12pt,at:left)}
  }
}
