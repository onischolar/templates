#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let units=affs.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let a=affs.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let aname(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super[\*]}]
  }
  let unitline(en:false)=units.enumerate()
    .filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[
      #if units.len()>1{[#(i+1). ]}#if en{unit-en(u)}else{u}
    ]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),
    numbering:"1",number-align:center+bottom,footer-descent:25%)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:9.5pt,spacing:9.5pt)
  let row(c,fs:10.5pt,pitch:18pt,font:zh-serif,weight:"regular",style:"normal",where:left)=block(width:100%,{
    set text(font:font,size:fs,weight:weight,style:style,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  v(6pt)
  row(meta.title,fs:15pt,pitch:20pt,font:zh-strong,weight:"bold",where:center)
  if authors.len()>0{row(authors.map(a=>aname(a)).join("，"),font:zh-fangsong,fs:10.5pt,pitch:18pt,where:center)}
  if units.len()>0{row([（#unitline()）],fs:9pt,where:center)}
  v(6pt)
  if named and (has(g("funding")) or has(g("author_bio")) or has(g("correspondence"))){
    place(bottom,float:true,block(width:100%,{
      if has(g("funding")){row([#strong[基金项目：]#g("funding")],fs:9pt,pitch:14pt)}
      if has(g("author_bio")){row([#strong[作者简介：]#g("author_bio")],fs:9pt,pitch:14pt)}
      if has(g("correspondence")){row([#strong[通信作者：]#g("correspondence")],fs:9pt,pitch:14pt)}
    }))
  }
  let abst(en:false)={
    let keys=("objective","methods","results","conclusion")
    let labs=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let src=keys.zip(labs).map(((k,l))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if has(c){[#strong([【#l】])#c]}
    }).filter(v=>v!=none)
    if src.len()>0{src.join()}else{s(if en{"abstract-en"}else{"abstract"})}
  }
  if has(abst()){row([#text(font:zh-strong)[摘 要：]#abst()],fs:9pt,pitch:18pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:18pt)}
  if has(g("classification")){row([#strong[中图分类号：]#g("classification")],fs:9pt)}
  if has(g("title_en")){
    v(8pt)
    row(g("title_en"),font:latin-serif,fs:14pt,pitch:20pt,weight:"bold",where:center)
  }
  let ea=authors.filter(a=>has(a.at("name_en",default:none)))
  if ea.len()>0{row(ea.map(a=>aname(a,en:true)).join(", "),font:latin-serif,fs:10.5pt,where:center)}
  if units.any(u=>has(unit-en(u))){
    row([(#unitline(en:true))],font:latin-serif,fs:10.5pt,style:"italic",where:center)
  }
  if has(abst(en:true)){row([#strong[Abstract:] #abst(en:true)],font:latin-serif,fs:10.5pt,pitch:18pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,fs:10.5pt,pitch:18pt)}
  v(9pt)
  set heading(numbering:(..nums)=>[#numbering("1.1.1",..nums.pos())#h(1em)],supplement:none)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set block(sticky:true,above:10pt,below:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,weight:"bold")[Fig. #numbering(c.numbering,..c.counter.get()) #t.body])
        parbreak()
      }
      align(center,c)
    }
    f
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let args=t.fields()
      let cells=args.remove("children")
      let head=cells.first()
      if head.func()!=table.header{f}else{
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let start=label("fruit-table-"+str(no)+"-"+str(f.location().page()))
        let continued=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,context{
          let first=query(start).at(0,default:none)
          if first!=none and here().page()>first.location().page(){
            block(width:100%,above:0pt,below:0pt,pad(bottom:4pt,align(center,[
              #text(font:zh-strong,size:10.5pt)[表 #no（续）]　#text(font:latin-serif,size:10.5pt,weight:"bold")[Table #no (Continued)]
            ])))
          }
        })
        args.insert("stroke",none)
        let bilingual=parts.len()>1
        block(width:100%,breakable:true,{
          [#metadata(none)#start]
          block(width:100%,sticky:true,align(center,{
            f.caption
            if bilingual{
              show block.where(above:.35em):it=>if it.body.func()!=align{
                align(center,text(font:latin-serif,size:10.5pt,weight:"bold")[Table #no #it.body])
              }
              parts.at(1)
            }
          }))
          v(5pt,weak:true)
          let tail=cells.slice(1)
          table(..args,
            table.header(repeat:true,continued,table.hline(stroke:.75pt),
              ..head.children,table.hline(stroke:.5pt)),..tail)
          if bilingual{
            show block.where(above:.35em):it=>if it.body.func()==align{it}
            parts.at(1)
          }
          if parts.len()>2{parts.slice(2).join()}
        })
      }
    }
  }
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献 References：],fs:10.5pt,font:zh-strong,weight:"bold"))
    let lines(k)={
      let a=(:)
      for ln in g(k).split("\n"){
        let parts=ln.split("=")
        if parts.len()>1 and parts.first()!=""{a.insert(parts.first(),parts.slice(1).join("="))}
      }
      a
    }
    let ov=lines("reference_override")
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if slots.bib_entries.len()>0 and ov.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:8pt)
      let entries=slots.bib_entries.enumerate().map(((i,e))=>{
        if has(ov.at(e.key,default:none)){
          if e.label==none{e.insert("label",[\[#(i+1)\]])}
          e.insert("body",ov.at(e.key))
        }
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:9pt,leading:8pt)
    }else{render-bib(slots.bibliography,size:9pt,leading:8pt)}

  }
}
