#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let cn=zh-serif;let hei=zh-strong;let kai=zh-kai;let fullw=481.7pt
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
  let frame=(width:210mm,height:285mm,margin:(top:80.9pt,bottom:58pt,x:56.8pt),header:context{
    let page=counter(page).get().first()
    set text(font:cn,size:8.8pt);set par(first-line-indent:0pt,leading:4.4pt,spacing:4.4pt,justify:false)
    let vol=g("volume");let issue=g("issue")
    if page==1{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),
        [#if ok(vol){[第#vol 卷]}#if ok(issue){[ 第#issue 期]}#if ok(g("publication_date")){linebreak();g("publication_date")}],
        [海　洋　通　报#linebreak()#text(font:latin-serif,size:8.2pt,weight:"bold")[MARINE SCIENCE BULLETIN]],
        [#if ok(vol){[Vol. #vol]}#if ok(issue){[, No. #issue]}])
    }else if calc.rem(page,2)==0{
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),str(page),[海　洋　通　报],if ok(vol){[#vol 卷]}else{[]})
    }else{
      grid(columns:(1fr,3fr,1fr),align:(left,center,right),if ok(issue){[#issue 期]}else{[]},[],str(page))
    }
    line(length:100%,stroke:.5pt)
  },header-ascent:10.8%,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:28pt)
  set text(font:cn,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20.6pt,all:true),leading:5.46pt,spacing:5.46pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:44mm,stroke:.5pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:8.8pt);show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let fields=(("received_date","收稿日期："),("final_date","修订日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_bio","通信作者："))
  let notes=if blind{()}else{fields.filter(x=>ok(g(x.first()))).map(x=>[#x.last()#g(x.first())])}
  let note-panel=block(width:100%,{
    set text(font:cn,size:8.8pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    line(length:44mm,stroke:.5pt);v(3pt)
    for note in notes{par(note)}
  })
  let front(with-note:false)={
    if ok(g("doi")){row([Doi: #g("doi")],fs:10.3pt,pitch:15.76pt,weight:"bold",below:6pt)}
    v(23.4pt)
    row([#meta.title#if with-note and notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:17.64pt,pitch:23.4pt,font:hei,at:center,below:15.76pt)
    if with-note and notes.len()>0{counter(footnote).update(0)}
    if authors.len()>0{row(names(),fs:11.76pt,pitch:15.76pt,font:kai,at:center,below:0pt);pad(x:21pt,row(addresses(),fs:8.82pt,pitch:13.2pt,at:center,below:13.2pt))}
    pad(x:25.5pt,{
      if ok(sl("abstract")){row([#text(font:hei)[摘 要：]#sl("abstract")],fs:8.82pt,pitch:13.2pt)}
      if meta.keywords_list.len()>0{row([#text(font:hei)[关键词：]#meta.keywords_list.join("；")],fs:8.82pt,pitch:13.2pt)}
      if ok(g("classification")) or ok(g("document_code")) or ok(g("article_number")){
        row([#if ok(g("classification")){[#text(font:hei)[中图分类号：]#g("classification")#h(1em)]}#if ok(g("document_code")){[#text(font:hei)[文献标识码：]#g("document_code")#h(1em)]}#if ok(g("article_number")){[#text(font:hei)[文章编号：]#g("article_number")]}],fs:8.82pt,pitch:13.2pt)
      }
    })
    if ok(g("title_en")) or ok(sl("abstract-en")){
      row(g("title_en"),fs:13.72pt,pitch:19.25pt,font:latin-serif,weight:"bold",at:center,above:15.76pt,below:8pt)
      if authors.any(a=>ok(a.at("name_en",default:""))){row(names(en:true),fs:10.29pt,pitch:15.76pt,font:latin-serif,at:center,below:0pt);pad(x:21pt,row(addresses(en:true),fs:8.82pt,pitch:13.2pt,font:latin-serif,at:center,below:8pt))}
      pad(x:25.5pt,{
        if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:8.82pt,pitch:13.2pt,font:latin-serif,at:left)}
        if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:8.82pt,pitch:13.2pt,font:latin-serif,at:left)}
      })
    }
    v(7.8pt)
  }
  let rawbody=sl("body")
  let nodes=rawbody.fields().at("children",default:(rawbody,))
  let i=nodes.position(x=>x.func()==heading)
  let intro=i!=none and nodes.at(i).depth==1 and nodes.at(i).body in ([引言],[前言],[绪论],[Introduction]) and (nodes.slice(i+1).find(x=>x.func()==heading)==none or nodes.slice(i+1).find(x=>x.func()==heading).depth==1)
  let body=if intro{
    let original=nodes.at(i)
    let target=original.at("label",default:none)
    let retained=heading(level:1,numbering:none,outlined:false,original.body)
    nodes.slice(0,i).join()+if target==none{retained}else{[#retained#target]}+nodes.slice(i+1).join()
  }else{rawbody}
  set heading(numbering:"1.1")
  show heading:set text(font:hei,size:11.76pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
  show heading.where(level:2):set text(size:10.3pt)
  show heading.where(level:3):set text(font:cn,size:10.3pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:cn,size:10.3pt)
  show heading:set par(first-line-indent:0pt,leading:5.46pt,spacing:5.46pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:5.46pt)
  show heading.where(level:1,numbering:none,outlined:false): h => {
    if intro and h.body==nodes.at(i).body {
      counter(heading).update(0)
    } else { h }
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图]);show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top);show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:cn,size:8.82pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2.2pt))
  show table.cell:set text(font:cn,size:7.84pt);show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2.2pt)),stroke:none,
        table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  let bilingual-tail(tail,n,kind)={show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]};tail}
  let table-note(tail)={show block:x=>if x.body.func()==align{set text(font:cn,size:8.82pt/0.85);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false);set align(left);x.body.body};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,));let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()));let tail=bits.slice(1).join()
      let token=("msb-table",f.location());let finish=("msb-footer",f.location());let head=t.children.at(0,default:none)
      let rendered={
      block(width:100%,sticky:true,above:7.8pt,below:f.gap,{
        metadata(token);strong(f.caption)
        row(bilingual-tail(tail,n,[Table]),fs:8.82pt,pitch:13.2pt,font:latin-serif,at:center,weight:"bold")
      })
      align(center,{
        show block:set block(breakable:true)
        if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
          let cont=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:right,context{
            let anchor=query(metadata).find(x=>x.value==token)
            if anchor!=none and here().page()>anchor.location().page(){
              block(width:100%,above:0pt,below:0pt,{
                text(font:hei,size:8.82pt)[表 #n #f.caption.body（续）];v(4pt)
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
              line(length:100%,stroke:if final{1pt}else{.5pt})
            }
          })
          table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2.2pt)),stroke:none,
            table.header(cont,table.hline(stroke:1pt),..head.children,table.hline(stroke:.5pt)),
            ..t.children.slice(1),table.footer(foot))
        }else{t}
      })
      table-note(tail);v(7.8pt)
      }
      if f.placement!=none and f.scope=="parent"{
        if measure(block(width:fullw,rendered)).height>650pt{set page(columns:1);rendered}
        else{place(top,scope:"parent",float:true,clearance:4pt,block(width:100%,breakable:false,rendered));place.flush()}
      }else{rendered}
    }
  }

  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let rendered=block(width:100%,above:7.8pt,below:7.8pt,align(center,{
        bits.first();v(f.gap)
        f.caption;row(bilingual-tail(tail,n,[Fig.]),fs:8.82pt,pitch:13.2pt,font:latin-serif,weight:"bold",at:center)
        table-note(tail)
      }))
      if f.placement!=none{place(top,scope:f.scope,float:true,clearance:4pt,rendered)}else{rendered}
    }
  }
  let main={
  body
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if ok(sl("appendix")){ render-appendix(sl("appendix")) }
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],above:12pt)}
  if slots.bib_entries.len()>0 or ok(sl("bibliography")){
    block(sticky:true,row([参 考 文 献],fs:8.82pt,pitch:13.2pt,font:cn,weight:"bold",at:center,above:7.8pt,below:7.8pt))
    let manual=slots.at("bib_manual", default: none)
    if ok(manual){render-bib(manual,size:8.82pt,leading:4.38pt,entry-spacing:4.38pt,hanging-indent:18.9pt)}
    let exact=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    for e in slots.bib_entries{
      let v=exact.find(x=>x.first()==e.key)
      set text(font:cn,size:8.8pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
      let content=if v!=none{v.last()}else{e.body}
      [#block(width:100%,breakable:true,above:0pt,below:4.5pt,{if e.label==none{set par(hanging-indent:18.9pt);content}else{grid(columns:(18.9pt,1fr),align:left+top,e.label,content)}})#if e.target!=none{label(e.target)}]
    }
  }
  }
  context{
    if measure(front(),width:fullw).height+(if notes.len()==0{0pt}else{measure(note-panel,width:fullw).height})+20pt>645pt{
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
