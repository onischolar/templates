#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=15.7pt
  let lead=pitch - size
  let width=151.2mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.24*fs,pitch - fs),spacing:lead,first-line-indent:0pt,justify:where==left)
      align(where,if indent>0pt{[#h(indent,weak:false)#c]}else{c})
    })
  }
  let double-rule=block(width:100%,above:0pt,below:0pt,stack(dir:ttb,spacing:1.5pt,line(length:100%,stroke:.4pt),line(length:100%,stroke:.4pt)))
  let units=authors.map(a=>{
    let us=a.affiliation_list.map(u=>u.name).dedup()
    [#a.name#if us.len()>0{[，#us.join("；")]}]
  }).join("；")
  let star-note=if not blind{
    let info=if g("author_bio")!=""{g("author_bio")}else{units}
    if info not in (none,[], ""){[作者简介：#info]}
    if g("funding")!=""{
      if info not in (none,[], ""){linebreak()}
      g("funding")
    }
    if has("acknowledgements"){linebreak();s("acknowledgements")}
  }else{[]}
  let hasstar=not blind and (g("author_bio")!="" or authors.len()>0 or g("funding")!="" or has("acknowledgements"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let folio=context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},text(size:10.5pt)[·#counter(page).display()·])
  set page(width:210mm,height:280mm,margin:(x:29.4mm,top:34mm,bottom:32mm),header:none,numbering:none,footer:folio,footer-descent:10mm)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let hnum(..n)={
    let a=n.pos()
    let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:if h.level==1{pitch}else{lead},below:if h.level==1{pitch}else{lead},sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:zh-sans,size:if h.level==1{11pt}else{size},[#n#h.body])))
    })
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  set footnote.entry(gap:3pt,indent:0pt,clearance:8pt,separator:line(length:38mm,stroke:.4pt))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    let mark=numbering(e.note.numbering,..counter(footnote).at(e.note.location()))
    set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:1.6em,leading:4pt,spacing:4pt,justify:true)
    block(breakable:true,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.6em)#e.note.body])
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if not other-style and (b.func()==link and b.dest in native) {flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  v(8mm)
  let mark=if hasstar{footnote(numbering:_=>"*",star-note)}else{[]}
  row([#meta.title#if g("subtitle")==""{mark}],fs:20pt,font:zh-sans,where:center,gap:12pt)
  if g("subtitle")!=""{row([——#g("subtitle")#mark],fs:14pt,font:zh-kai,where:center,gap:12pt)}
  if g("title_en")!=""{row(g("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,gap:7pt)}
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:13pt,font:zh-kai,weight:"bold",where:center,gap:18pt)}
  if has("abstract") or meta.keywords_list.len()>0 or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(12pt)
    double-rule
    v(6pt)
    if has("abstract"){row([#text(font:zh-sans,weight:"bold")[摘　要：]#notes(s("abstract"))],font:zh-fangsong,indent:2em,gap:0pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("　")],font:zh-fangsong,indent:2em,gap:0pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("  ")],font:latin-serif,indent:2em,gap:0pt)}
    if has("abstract-en"){row([#strong[Abstract: ]#notes(s("abstract-en"))],font:latin-serif,indent:2em,gap:0pt)}
    v(6pt)
    double-rule
    v(8pt)
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.5pt}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if t.func()!=table or f.caption==none{f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("swr-table-start-"+str(no))
      let same=t.columns.all(x=>x==auto)
      let tw=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here().page()>first.page
        let title=block(width:tw,sticky:true,above:0pt,below:4pt,align(left,text([续表 #no],font:face,size:9pt)))
        let extra=if continued{measure(title,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(title))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.75pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(width:100%,breakable:true,above:pitch,below:pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        f.body
      })
    }
  }

  context{
    // Native footnotes must not be left before their in-text marker when a
    // dense first paragraph follows a tall title/abstract block. Reserve
    // its measurable space, but let a genuinely long note span pages.
    let items=s("body").fields().at("children",default:(s("body"),))
    let k=items.position(el=>el.func()==footnote)
    let start=if k==none{0}else{items.slice(0,k).enumerate().filter(((i,el))=>el.func()==parbreak).map(((i,el))=>i+1).at(-1,default:0)}
    let after=if k==none{none}else{items.slice(k).position(el=>el.func()==parbreak)}
    let stop=if after==none{items.len()}else{k+after}
    let first=if k==none{()}else{items.slice(start,stop)}
    let titles=items.slice(0,start).filter(el=>el.func()==heading).len()
    let note-items=first.filter(el=>el.func()==footnote)
    if k != none and k < 80 and note-items.len() > 0{
      let nh=measure(block(width:width,{
        set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        for el in note-items{block(above:3pt,flatten(el.body))}
      }),width:width).height
      let longest=calc.max(..note-items.map(el=>measure(block(width:width,{
        set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        flatten(el.body)
      }),width:width).height))
      let sh=if hasstar{measure(block(width:width,text(size:9pt,star-note)),width:width).height}else{0pt}
      let bh=measure(block(width:width,first.filter(el=>el.func()!=footnote and repr(el.func())!="context").join()),width:width).height
      let needed=titles*2*pitch+bh+nh+sh+18pt
      let fheight=measure(block(width:width,{
        v(8mm)
        row(meta.title,fs:20pt,font:zh-sans,where:center,gap:12pt)
        if g("subtitle")!=""{row(g("subtitle"),fs:14pt,font:zh-kai,where:center,gap:12pt)}
        if g("title_en")!=""{row(g("title_en"),fs:14pt,font:latin-serif,where:center,gap:7pt)}
        if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:13pt,font:zh-kai,where:center,gap:18pt)}
        if has("abstract") or meta.keywords_list.len()>0 or has("abstract-en") or meta.keywords_en_list.len()>0{
          v(12pt);double-rule;v(6pt)
          if has("abstract"){row(flatten(s("abstract")),font:zh-fangsong,indent:2em,gap:0pt)}
          if meta.keywords_list.len()>0{row(meta.keywords_list.join("　"),font:zh-fangsong,indent:2em,gap:0pt)}
          if meta.keywords_en_list.len()>0{row(meta.keywords_en_list.join("  "),font:latin-serif,indent:2em,gap:0pt)}
          if has("abstract-en"){row(flatten(s("abstract-en")),font:latin-serif,indent:2em,gap:0pt)}
          v(6pt);double-rule;v(8pt)
        }
      }),width:width).height
      let remain=280mm - 34mm - 32mm - fheight
      if longest < 0.25*(280mm - 34mm - 32mm) and nh < 0.55*(280mm - 34mm - 32mm) and needed > remain{pagebreak(weak:true)}
    }
  }
  notes(s("body"))
  if has("appendix"){
    {
      let ap-content=s("appendix")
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
        notes(run.join())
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
    }
  }
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let lang=meta.at("lang",default:"zh-CN")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant"){[本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。]}
      else if meta.at("lang_code",default:"zh")=="zh"{[本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。]}
      else{[This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.]}
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
}
