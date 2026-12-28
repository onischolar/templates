#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let review=g("article_type")=="review"
  let pitch=if review{17.94pt}else{23.4pt}
  let leftmargin=if review{90pt}else{53.85pt}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let contacts=g("corresponding_indices").replace("，",",").split(",")
  let stars=if ok(g("funding")){"**"}else{"*"}
  let names(en:false)=authors.enumerate().map(((i,a))=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}#if str(i+1) in contacts{super(stars)}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[#sym.bracket.l#items.join(if en{[; ]}else{[；]})#sym.bracket.r]}
  }
  let row(c,fs:12pt,p:23.4pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:p - fs,spacing:p - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:leftmargin,top:72pt,bottom:72pt),
    header:context{if not review and here().page()>1{line(length:100%,stroke:.5pt)}},
    header-ascent:15%,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:pitch - 12pt,spacing:pitch - 12pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      if (g("funding"),g("author_contact"),g("corresponding_bio")).any(ok){line(length:26%,stroke:.5pt)}
      if ok(g("funding")){row([#super("*") #g("funding")],fs:10.5pt,p:15.6pt)}
      if ok(g("corresponding_bio")){row([#super(stars) 通信作者 #g("corresponding_bio")],fs:10.5pt,p:15.6pt)}
      if ok(g("author_contact")){row([第一作者 #g("author_contact")],fs:10.5pt,p:15.6pt)}
    }
  }
  row([#meta.title#if not blind and ok(g("funding")){super("*")}],fs:15pt,p:20pt,font:zh-strong,weight:"bold",at:center,below:12pt)
  row(names(),fs:10.5pt,p:15.6pt,at:center)
  row(addresses(),fs:10.5pt,p:15.6pt,at:center,below:12pt)
  if ok(notes()){place(bottom,float:true,clearance:10pt,notes())}
  if ok(sl("abstract")){row([#strong[摘要：]#sl("abstract")],p:pitch)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],p:pitch)}
  let info=(("classification","中图分类号："),("document_code","文献标识码："),("article_number","文章编号："),("doi","doi：")).filter(pair=>ok(g(pair.first())))
  if info.len()>0{row(info.map(((k,n))=>[#n#g(k)]).join(h(1em)),p:18pt)}
  row(g("title_en"),fs:15pt,p:20pt,font:latin-serif,weight:"bold",at:center,above:18pt,below:12pt)
  row(names(en:true),fs:12pt,p:18pt,font:latin-serif,at:center)
  row(addresses(en:true),fs:12pt,p:18pt,font:latin-serif,at:center,below:12pt)
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],p:23.4pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],p:23.4pt,font:latin-serif)}
  v(pitch - 12pt)
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading.where(level:1):h=>context{if intro and h.numbering!=none and counter(heading).get().first()==1{[]}else{h}}
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:pitch - 12pt,spacing:pitch - 12pt,justify:false)
  show heading:set block(sticky:true,above:pitch - 12pt,below:pitch - 12pt)
  show heading.where(level:1):set block(above:pitch - 12pt + 6pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:3pt)),stroke:none,
        table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table):f=>{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      block(width:100%,sticky:true,above:8pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
      v(8pt)
    }
  }
  body
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],p:pitch)}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],p:pitch,weight:"bold",above:6pt))
    render-bib(sl("bibliography"),size:12pt,leading:11.4pt)
  }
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
}
