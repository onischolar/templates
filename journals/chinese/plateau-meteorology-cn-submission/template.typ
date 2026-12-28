#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let cn=zh-serif
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let row(c,fs:10.5pt,pitch:23.4pt,font:cn,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let addresses(en:false)={
    let actual=units.filter(u=>not en or translated(u)!=none)
    for (i,n) in actual.enumerate(){
      let addr=if en{translated(n).name_en}else{n}
      row([#if i==0{[(]}#if units.len()>1{[#num(n). ]}#addr#if i==actual.len()-1{[)]}else{[；]}],fs:if en{7.5pt}else{9pt},pitch:23.4pt,at:center,style:if en{"italic"}else{"normal"})
      if i < actual.len() - 1{v(14pt)}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:54pt,y:72pt),numbering:none,header:none,footer:none)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:44mm,stroke:.45pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let fields=(("received_date","收稿日期："),("final_date","定稿日期："),("funding","资助项目："),("author_bio","作者简介："),("corresponding_bio","通信作者："))
  let notes=if blind{()}else{fields.filter(x=>ok(g(x.first()))).map(x=>[#x.last()#g(x.first())])}
  if not blind and ok(g("graduation_date")){row([毕业时间：#g("graduation_date")],fs:9pt,pitch:16pt)}
  v(12pt)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:14pt,pitch:31pt,weight:"bold",at:center)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{v(30pt);row(names(),fs:10.5pt,pitch:23.4pt,at:center)}
  if units.len()>0{v(25pt);addresses()}
  if ok(sl("abstract")){v(23.4pt);row([#strong[摘要：]#sl("abstract")],fs:9pt,pitch:23.4pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:23.4pt,above:8pt)}
  if ok(g("article_number")) or ok(g("classification")) or ok(g("document_code")){
    row([#if ok(g("article_number")){[#strong[文章编号：]#g("article_number")#h(1em)]}#if ok(g("classification")){[#strong[中图分类号：]#g("classification")#h(1em)]}#if ok(g("document_code")){[#strong[文献标识码：]#g("document_code")]}],fs:9pt,pitch:23.4pt,above:8pt)
  }
  if ok(g("doi")){row([DOI: #g("doi")],fs:9pt,pitch:23.4pt)}
  if ok(g("cstr")){row([CSTR: #g("cstr")],fs:9pt,pitch:23.4pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:cn,size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:12.9pt,spacing:12.9pt,justify:false)
  show heading:set block(sticky:true,above:12.9pt,below:12.9pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,
        table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  let bilingual-tail(tail,n,kind)={show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]};tail}
  let table-note(tail)={show block:x=>if x.body.func()==align{set text(font:cn,size:7.5pt/0.85);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false);x.body};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,));let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()));let tail=bits.slice(1).join()
      let token=("plateau-table",f.location());let head=t.children.at(0,default:none)
      block(width:100%,sticky:true,above:15.6pt,below:f.gap,{
        metadata(token);f.caption
        row(bilingual-tail(tail,n,[Table]),fs:9pt,pitch:14pt,font:latin-serif,at:center)
      })
      align(center,{
        show block:set block(breakable:true)
        if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
          let cont=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,context{
            let anchor=query(metadata).find(x=>x.value==token)
            if anchor!=none and here().page()>anchor.location().page(){
              block(width:100%,above:0pt,below:0pt,{
                text(font:cn,size:9pt)[表#n（续）];linebreak()
                text(font:latin-serif,size:9pt)[Table #n, Continued];v(4pt)
              })
            }
          })
          table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,
            table.header(cont,table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt)),
            ..t.children.slice(1),table.hline(stroke:.75pt))
        }else{t}
      })
      table-note(tail);v(15.6pt)
    }
  }

  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let rendered=block(width:100%,above:15.6pt,below:15.6pt,align(center,{
        bits.first();v(f.gap)
        f.caption;row(bilingual-tail(tail,n,[Fig.]),fs:9pt,pitch:14pt,font:latin-serif,at:center)
        table-note(tail)
      }))
      rendered
    }
  }
  sl("body")
  if ok(sl("appendix")){{
      let ap-content=sl("appendix")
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
        run.join()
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
    }}
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],above:12pt)}
  if slots.bib_entries.len()>0 or ok(sl("bibliography")){
    block(sticky:true,row([参考文献：],fs:9pt,pitch:23.4pt,weight:"bold",above:12pt,below:6pt))
    let manual=slots.at("bib_manual", default: none)
    if ok(manual){render-bib(manual,size:9pt,leading:14.4pt,entry-spacing:14.4pt,hanging-indent:18pt)}
    let pairs(k)=g(k).split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let exact=pairs("reference_text");let translate=pairs("references_en");let order=pairs("reference_order")
    let items=slots.bib_entries
    if items.len()>0 and order.map(x=>x.first()).dedup().len()==order.len() and items.all(e=>order.any(x=>x.first()==e.key)){
      items=items.sorted(key:e=>lower(order.find(x=>x.first()==e.key).last()))
    }
    for e in items{
      let v=exact.find(x=>x.first()==e.key);let tr=translate.find(x=>x.first()==e.key)
      set text(font:cn,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:18pt,leading:14.4pt,spacing:14.4pt,justify:false)
      [#block(width:100%,breakable:true,above:0pt,below:14.4pt,{
        if e.label!=none{e.label;h(.5em)}
        if v!=none{v.last()}else{e.body}
        if tr!=none{[ #tr.last()]}
      })#if e.target!=none{label(e.target)}]
    }
  }
  if ok(g("title_en")) or ok(sl("abstract-en")){
    v(18pt);row(g("title_en"),fs:14pt,pitch:31pt,font:latin-serif,weight:"bold",at:center)
    if authors.any(a=>ok(a.at("name_en",default:""))){v(19pt);row(names(en:true),fs:10.5pt,pitch:23.4pt,font:latin-serif,at:center);v(10pt);addresses(en:true)}
    if ok(sl("abstract-en")){row([#strong[Abstract：]#sl("abstract-en")],fs:10.5pt,pitch:23.4pt,font:latin-serif,above:12pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words：]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:23.4pt,font:latin-serif,above:10pt)}
  }
}
