#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{block(width:100%,inset:(bottom:5pt),align(left,[续表]))})
  let present(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  
  let authors=if blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  let size=10.5pt
  let endnotes=true
  let lead=4pt
  let target(n)=label("nxss-endnote-"+str(n))
  let geo=(paper:"a4",margin:(x:25mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..geo,columns:2)
  set columns(gutter:6mm)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(body,face:zh-serif,fs:9pt,weight:"regular",where:left,gap:3pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.2,spacing:fs*.2,justify:where==left)
    align(where,body)
  })
  let print-author(a,en:false)={
    let translated=a.at("name_en",default:"")
    if en and present(translated){translated}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(u=>str(units.position(x=>x==u)+1)).join(","))}
  }
  let unit-list(en:false)={
    let result=()
    for (i,u) in units.enumerate(){
      let tr=raw.find(x=>x.name==u and present(x.at("name_en",default:"")))
      let val=if en{if tr!=none{tr.name_en}}else{u}
      if present(val){result.push(if units.len()>1{[#(i+1). #val]}else{val})}
    }
    result.join(if en{"; "}else{"；"})
  }
  let front()={
    row(meta.title,face:zh-serif,fs:22pt,weight:"bold",where:center,gap:21pt,sticky:true)
    if present(val("subtitle")){row([——#val("subtitle")],face:zh-kai,fs:16pt,where:center,gap:12pt,sticky:true)}
    if authors.len()>0{
      row(authors.map(a=>print-author(a)).join("，"),face:zh-kai,fs:14pt,where:center,gap:12pt,sticky:true)
      if units.len()>0{row([（#unit-list()）],face:zh-serif,fs:10.5pt,where:center,gap:10pt,sticky:present(sect("abstract")))}
    }
    if present(sect("abstract")) or meta.keywords_list.len()>0 or present(val("clc")) or present(val("document_code")){
      block(width:100%,inset:(x:9mm),above:4pt,below:9pt,{
        line(length:100%,stroke:.5pt)
        v(4pt)
        if present(sect("abstract")){row([#strong[摘要：]#sect("abstract")],face:zh-kai,fs:9.5pt,sticky:meta.keywords_list.len()>0)}
        if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai,fs:9.5pt)}
        if present(val("clc")) or present(val("document_code")){
          row({
            if present(val("clc")){[#strong[中图分类号：]#val("clc")]}
            if present(val("document_code")){h(2em);[#strong[文献标志码：]#val("document_code")]}
          },fs:9pt,gap:3pt)
        }
        line(length:100%,stroke:.5pt)
      })
    }
  }
  let note-fields=if blind {()}else{(("author_bio","作者简介："),("funding","基金项目：")).filter(p=>present(val(p.first())))}
  let first-foot()=block(width:100%,{
    set text(font:zh-kai,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    line(length:35%,stroke:.5pt)
    for (k,l) in note-fields{[#strong[#l]#val(k)];parbreak()}
  })
  let english()={
    if present(val("title_en")){row(val("title_en"),face:latin-serif,fs:12pt,weight:"bold",where:center,gap:8pt,sticky:true)}
    if authors.len()>0{
      row(authors.map(a=>print-author(a,en:true)).join(", "),face:latin-serif,fs:10.5pt,where:center,sticky:true)
      let org=unit-list(en:true)
      if present(org){row([(#org)],face:latin-serif,fs:9pt,where:center,sticky:present(sect("abstract-en")))}
    }
    if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:10.5pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt)}
  }
  // The journal distinguishes explanatory notes from numbered references.
  set footnote(numbering:"①")
  set footnote.entry(separator:if endnotes{[]}else{line(length:35%,stroke:.5pt)},clearance:if endnotes{0pt}else{8pt},gap:if endnotes{0pt}else{3pt})
  show footnote.entry: e=>if endnotes{none}else{e}
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show footnote: f=>if endnotes{
    context{
      let n=counter(footnote).at(f.location()).first()
      super(link(target(n),numbering("①",n)))
    }
  }else{f}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1",n.last())}
    else if n.len()==4{[（#numbering("1",n.last())）]}
    else{numbering("a.",n.last())}
  })
  show heading:set text(font:zh-strong,size:size,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading:set align(left)
  show heading.where(level:1):set block(inset:(left:2em))
  show ref:it=>{if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}}
  show quote.where(block:true):set text(font:zh-fangsong)
  show quote.where(block:true):set block(inset:(left:2em,right:0pt),above:lead,below:lead)
  set figure(numbering:"1")
  show figure:set block(above:4pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.words
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
    }
    p.body
    if not p.above{block(width:100%,above:4pt,align(center,p.captions))}
    if p.note!=none{block(width:100%,above:3pt,align(left,p.note))}
    // Explanatory markers are already collected into one numbered endnote list.
    if not endnotes{p.footnotes}
  })
  set math.equation(numbering:"(1)",number-align:end)
  let body=sect("body")
  context{
      let fh=measure(block(width:100%,front()),width:160mm).height
      let nh=if note-fields.len()>0{measure(first-foot(),width:80mm).height}else{0pt}
      if not present(body){
        set page(..geo,columns:1)
        front()
        if note-fields.len()>0{first-foot()}
      }else if fh + nh + 45pt > 246mm{
        set page(..geo,columns:1)
        if note-fields.len()>0 and nh < 45mm{place(bottom,float:true,clearance:6pt,first-foot())}
        front()
        if nh >= 45mm{first-foot()}
        set page(..geo,columns:2)
        body
      }else{
        place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,front()))
        if note-fields.len()>0{place(bottom,float:true,clearance:6pt,first-foot())}
        body
      }
      if present(sect("appendix")){
        let app-label = [附录]
        let app = sect("appendix")
        let app-number(..args) = {
          let ns = args.pos()
          if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
        }
        let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
        set heading(numbering: app-number, supplement: app-label)
        counter(heading).update(0)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        show heading.where(level: 1): h => {
          counter(figure.where(kind: image)).update(0)
          counter(figure.where(kind: table)).update(0)
          counter(math.equation).update(0)
          h
        }
        show figure.where(kind: image): set figure(numbering: app-item-number)
        show figure.where(kind: table): set figure(numbering: app-item-number)
        show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
        let children = app.at("children", default: (app,))
        if not children.any(h => h.func() == heading and h.depth == 1) {
          heading(numbering: none, [#app-label A])
          counter(heading).update(1)
        }
        app
      }
      if not blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
      context{
        let items=query(footnote)
        if items.len()>0{
          block(width:100%,sticky:true,below:4pt,{line(length:40%,stroke:.5pt);v(3pt);text(font:zh-strong,weight:"bold")[注释：]})
          for f in items{
            let n=counter(footnote).at(f.location()).first()
            block(width:100%,{
              set text(font:zh-serif,size:9pt)
              set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
              [#numbering("①",n)#target(n) #f.body]
            })
          }
        }
      }
      if present(sect("bibliography")){
        row([参考文献：],face:zh-strong,weight:"bold",where:left,sticky:true)
        render-bib(sect("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
      }
      if present(val("title_en")) or present(sect("abstract-en")) or meta.keywords_en_list.len()>0{
        english()
      }
      if not blind{
        let contact=(( "corresponding_info","通信作者："),("contact_address","联系方式：")).filter(x=>present(val(x.first())))
        if contact.len()>0{
          for (k,l) in contact{row([#strong[#l]#val(k)],face:zh-serif,fs:9pt)}
        }
      }
  }
}
