#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:15pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(width:595.32pt,height:841.92pt,margin:(top:72pt,bottom:72pt,left:68pt,right:64.3pt),
    header:context{
      if here().page()==1{
        row([天津师范大学学报（基础教育版）],fs:8.5pt,pitch:12pt,at:center)
        row([Journal of Tianjin Normal University (Elementary Education Edition)],fs:8.5pt,pitch:12pt,font:latin-serif,at:center)
        v(2pt)
        line(length:100%,stroke:.6pt)
      }
    },header-ascent:15%,numbering:"1",number-align:center)
  set page(..frame,columns:2)
  set columns(gutter:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.22pt,spacing:5.22pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    row(meta.title,fs:21pt,pitch:29pt,font:zh-strong,weight:"regular",at:center,above:15pt,below:10pt)
    row(names(),fs:16pt,pitch:21pt,font:zh-kai,at:center)
    row(addresses(),fs:8.5pt,pitch:13.9pt,at:center,below:10pt)
    if ok(sl("abstract")){row([#text(font:zh-strong)[摘 要：]#sl("abstract")],fs:8.5pt,pitch:13.9pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:8.5pt,pitch:13.9pt)}
    let codes=(("classification","中图分类号："),("document_code","文献标志码：")).filter(pair=>ok(g(pair.first())))
    if codes.len()>0{row(codes.map(((k,n))=>[#text(font:zh-strong,n)#g(k)]).join(h(1em)),fs:8.5pt,pitch:13.9pt,below:8pt)}
    v(10.5pt)
  }
  let notes()={
    if not blind{
      if (g("funding"),g("author_bio"),g("corresponding_bio")).any(ok){line(length:26%,stroke:.5pt)}
      for (k,n) in (("author_bio","作者简介："),("corresponding_bio","通信作者："),("funding","基金项目：")){
        if ok(g(k)){row([#n#g(k)],fs:8.5pt,pitch:13.5pt,below:2.5pt)}
      }
    }
  }
  let english()={
    row(g("title_en"),fs:14pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:12pt,below:8pt)
    row(names(en:true),fs:10.5pt,pitch:15.7pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:8.5pt,pitch:13.9pt,font:latin-serif,at:center,below:8pt)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:15.7pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:15.7pt,font:latin-serif)}
  }
  let body=sl("body")
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.22pt,spacing:5.22pt,justify:false)
  show heading:set block(sticky:true,above:5.22pt,below:5.22pt)
  show heading.where(level:2):head=>block(width:100%,sticky:true,inset:(left:17pt),head)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:6.5pt)
  set table(align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:6.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none or (f.scope=="parent" and f.placement!=none){f}else{
      block(width:100%,sticky:true,above:5.1pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
    }
  }
  let main={
    sl("body")
    if ok(sl("appendix")){
    let appendix-content = sl("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
    if slots.bib_entries.len()>0 or ok(sl("bibliography")){
      block(sticky:true,row([参考文献],fs:8.5pt,pitch:12pt,font:zh-strong,at:left,above:7.8pt))
      render-bib(sl("bibliography"),size:8.5pt,leading:3.5pt)
    }
  }
  let full-front()=block(width:100%,{front()})
  let end-en()=block(width:100%,{english()})
  context{
    let has-notes=not blind and (g("funding"),g("author_bio"),g("corresponding_bio")).any(ok)
    let note-height=if has-notes{measure(notes(),width:463pt).height}else{0pt}
    let fits-footer=has-notes and note-height <= 52pt
    let footer()=context{
      if here().page()==1 and fits-footer{
        notes()
        v(3pt)
      }
      set par(first-line-indent:0pt)
      align(center,text(font:zh-serif,size:9pt,counter(page).display("1")))
    }
    let paper=(..frame,footer:footer(),footer-descent:5pt)
    set page(..paper,columns:2)
    if measure(full-front(),width:463pt).height+(if has-notes and not fits-footer{note-height}else{0pt})+14pt>697.9pt{
      set page(..paper,columns:1)
      full-front()
      if has-notes and not fits-footer{notes()}
      set page(..paper,columns:2)
      main
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,full-front())
      if has-notes and not fits-footer{notes()}
      main
    }
    if (g("title_en"),sl("abstract-en"),meta.keywords_en_list.len()>0).any(x=>ok(x) and x!=false){
      if measure(end-en(),width:463pt).height>690pt{
        set page(..paper,columns:1)
        end-en()
      }else{
        place(bottom,scope:"parent",float:true,clearance:9pt,end-en())
      }
    }
  }
}
