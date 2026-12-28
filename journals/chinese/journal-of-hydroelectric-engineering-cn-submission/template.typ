#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let cn=zh-serif;let hei=zh-strong;let kai=zh-kai;let fullw=481.9pt
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let row(c,fs:10.5pt,pitch:15.6pt,font:cn,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let frame=(paper:"a4",margin:(top:104.9pt,bottom:56.7pt,x:56.7pt),header:context{
    let p=counter(page).get().first()
    set text(font:cn,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    if p==1{
      align(center,{text(font:cn,size:10.5pt)[水 力 发 电 学 报];linebreak();text(font:latin-serif,size:9pt)[Journal of Hydroelectric Engineering]})
    }else{
      if calc.rem(p,2)==0{
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),str(p),[],[水力发电学报])
      }else{
        let title=if meta.title.clusters().len()>30{meta.title.clusters().slice(0,30).join()+"…"}else{meta.title}
        grid(columns:(9fr,1fr),align:(left,right),[#if authors.len()>0{authors.first().name;if authors.len()>1{[，等]};[：]}#title],str(p))
      }
    }
    if p==1{line(length:100%,stroke:1pt);v(2.4pt);line(length:100%,stroke:.5pt)}else{line(length:100%,stroke:.75pt);v(13.3pt)}
  },header-ascent:10.8%,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:30.4pt)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:44mm,stroke:.5pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:7.5pt);show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let fields=(("received_date","收稿日期："),("final_date","接受日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_bio","通信作者："))
  let notes=if blind{()}else{fields.filter(x=>ok(g(x.first()))).map(x=>[#x.last()#g(x.first())])}
  let note-panel=block(width:100%,{
    set text(font:cn,size:7.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    line(length:44mm,stroke:.5pt);v(3pt)
    for note in notes{par(note)}
  })
  let front(with-note:false)={
    v(23.4pt)
    row([#meta.title#if with-note and notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:18pt,pitch:24pt,font:hei,at:center,above:0pt,below:7.8pt)
    if with-note and notes.len()>0{counter(footnote).update(0)}
    if authors.len()>0{row(names(),fs:10.5pt,pitch:15.6pt,font:kai,at:center,below:3.9pt);pad(x:21pt,row(addresses(),fs:7.5pt,pitch:12pt,at:center,below:7.8pt))}
    pad(x:21pt,{
      if ok(sl("abstract")){row([#strong[摘  要：]#sl("abstract")],fs:9pt,pitch:15.6pt)}
      if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:15.6pt)}
      if ok(g("classification")) or ok(g("document_code")) or ok(g("doi")){
        row([#if ok(g("classification")){[#strong[中图分类号：]#g("classification")#h(1em)]}#if ok(g("document_code")){[#strong[文献标志码：]#g("document_code")#h(1em)]}#if ok(g("doi")){[DOI: #g("doi")]}],fs:9pt,pitch:15.6pt)
      }
      if not blind and ok(g("citation_info")){row([#strong[论文引用格式：]#g("citation_info")],fs:8pt,pitch:12pt,above:7.8pt)}
    })
    if ok(g("title_en")) or ok(sl("abstract-en")){
      row(g("title_en"),fs:16pt,pitch:21pt,font:latin-serif,weight:"bold",at:center,above:12pt,below:7.8pt)
      if authors.any(a=>ok(a.at("name_en",default:""))){row(names(en:true),fs:10.5pt,pitch:15.6pt,font:latin-serif,at:center,below:3.9pt);pad(x:21pt,row(addresses(en:true),fs:9pt,pitch:15.6pt,font:latin-serif,at:center,below:7.8pt))}
      pad(x:21pt,{
        if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:15.6pt,font:latin-serif,at:left)}
        if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.6pt,font:latin-serif,at:left)}
      })
    }
    v(7.8pt)
  }
  let body=sl("body")
  let body-heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=body-heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:cn,size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading.where(level:2):set text(size:10.5pt);show heading.where(level:3):set text(size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图]);show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top);show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:cn,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:1.5pt))
  show table.cell:set text(font:cn,size:9pt);show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:1.5pt)),stroke:none,
        table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
    }else{t}
  }
  let bilingual-tail(tail,n,kind)={show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]};tail}
  let table-note(tail)={show block:x=>if x.body.func()==align{set text(font:cn,size:7.5pt/0.85);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false);x.body};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,));let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()));let tail=bits.slice(1).join()
      let token=("hydro-table",f.location());let finish=("hydro-foot",f.location());let head=t.children.at(0,default:none)
      let rendered={
      block(width:100%,sticky:true,above:7.8pt,below:f.gap,{
        metadata(token);strong(f.caption)
        row(bilingual-tail(tail,n,[Table]),fs:9pt,pitch:12pt,font:latin-serif,at:center,weight:"bold")
      })
      align(center,{
        show block:set block(breakable:true)
        if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
          let cont=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:right,context{
            let anchor=query(metadata).find(x=>x.value==token)
            if anchor!=none and here().page()>anchor.location().page(){
              block(width:100%,above:0pt,below:0pt,{
                text(font:hei,size:9pt)[续表];v(4pt)
              })
            }
          })
          let foot=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,{
            metadata(finish)
            context{
              let anchors=query(metadata).filter(x=>x.value==finish)
              let last=anchors.at(-1,default:none)
              let pos=here().position()
              let final=last!=none and pos.page==last.location().position().page and calc.abs(pos.x - last.location().position().x) < 2pt and calc.abs(pos.y - last.location().position().y) < 2pt
              line(length:100%,stroke:if final{1.5pt}else{.5pt})
            }
          })
          table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:1.5pt)),stroke:none,
            table.header(cont,table.hline(stroke:1.5pt),..head.children,table.hline(stroke:.5pt)),
            ..t.children.slice(1),table.footer(foot))
        }else{t}
      })
      table-note(tail);v(7.8pt)
      }
      if f.placement!=none and f.scope=="parent"{
        if measure(block(width:fullw,rendered)).height>655pt{set page(columns:1);rendered}
        else{place(top,scope:"parent",float:true,clearance:4pt,block(width:100%,breakable:false,rendered));place.flush()}
      }else{rendered}
    }
  }
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let parts=block(width:100%,above:7.8pt,below:7.8pt,align(center,{
        bits.first();v(f.gap);f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:9pt,pitch:12pt,font:latin-serif,at:center,weight:"bold")
        table-note(tail)
      }))
      if f.placement!=none{place(top,scope:f.scope,float:true,clearance:4pt,parts)}else{parts}
    }
  }
  let main={
  body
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
    block(sticky:true,row([参考文献（References）],fs:9pt,pitch:12pt,font:cn,weight:"bold",at:center,above:7.8pt,below:7.8pt))
    let manual=slots.at("bib_manual", default: none)
    if ok(manual){render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)}
    let tr=g("references_en").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let exact=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    for e in slots.bib_entries{
      let v=exact.find(x=>x.first()==e.key)
      set text(font:cn,size:7.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
      let content={if v!=none{v.last()}else{e.body};let translated=tr.find(x=>x.first()==e.key);if translated!=none{linebreak();translated.last()}}
      [#block(width:100%,breakable:true,above:0pt,below:4.5pt,{if e.label==none{set par(hanging-indent:18pt);content}else{grid(columns:(18pt,1fr),align:left+top,e.label,content)}})#if e.target!=none{label(e.target)}]
    }
  }
  }
  context{
    if measure(front(),width:fullw).height+(if notes.len()==0{0pt}else{measure(note-panel,width:fullw).height})+20pt>660pt{
      set page(..frame,columns:1)
      front(with-note:true)
      set page(..frame,columns:2)
      main
    }else{
      place(top,scope:"parent",float:true,clearance:7.8pt,front())
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:7.8pt,note-panel)}
      main
    }
  }
}
