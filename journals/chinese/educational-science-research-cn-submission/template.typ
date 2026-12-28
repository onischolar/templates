#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let display-name(a,en:false)=a.at(if en{"name_en"}else{"name"},default:"")
  let names(en:false)=authors.map(a=>{
    let name=display-name(a,en:en)
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(idx)
    if ok(name){[#name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let entries=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if entries.len()>0{[(#entries.join([; ]))]}
  }
  let row(c,fs:9pt,pitch:16.8pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let pair(label,k,en:false)=if named and ok(get(k)){row([#text(font:if en{latin-serif}else{zh-strong})[#label] #get(k)],fs:9pt,pitch:13pt,font:if en{latin-serif}else{zh-serif})}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let col-count=if get("layout")=="单栏"{1}else{2}
  let paper=(paper:"a4",margin:(x:61pt,top:68pt,bottom:58pt),numbering:"1",number-align:center)
  set page(..paper,columns:col-count)
  set columns(gutter:19.8pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6.45pt,spacing:6.45pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let front()={
    row(meta.title,fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",at:center,below:10.5pt)
    block(width:100%,inset:(x:0pt,y:0pt),{
    if ok(sl("abstract")){row([#text(font:zh-strong,size:9pt)[［摘要］]#sl("abstract")],fs:9pt,pitch:15.2pt,font:zh-serif,above:5.25pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,size:9pt)[［关键词］]#meta.keywords_list.join("；")],fs:9pt,pitch:15.2pt,font:zh-serif)}
    let descriptors=(
      if ok(get("classification")){[［中图分类号］#get("classification")]},
      if ok(get("document_code")){[［文献标识码］#get("document_code")]},
      if ok(get("article_number")){[［文章编号］#get("article_number")]},
    ).filter(ok)
    if descriptors.len()>0{row(descriptors.join(h(1em)),fs:9pt,pitch:15.2pt)}
    })
  }
  let english()={
    row(get("title_en"),fs:15.72pt,pitch:22pt,font:latin-serif,weight:"bold",at:center,above:9.45pt)
    row(names(en:true),fs:10.5pt,pitch:15pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:10.5pt,pitch:16.95pt,font:latin-serif,at:center)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16.95pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16.95pt,font:latin-serif,below:16.8pt)}
  }
  let body=sl("body")
  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    if a.len()==1{[ #numbering("一",a.first())、]}
    else if a.len()==2{[(#numbering("一",a.last()))]}
    else if a.len()==3{[#a.last().]}
    else{[(#a.last())]}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:7pt,below:7pt)
  set footnote(numbering:"①")
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure:set block(above:7.5pt,below:7.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set figure.caption(separator:h(.5em))
  set table(align:(x,y)=>if y==0{center+top}else{left+top},inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

  context{
    let frame=paper
    let have-identity=named and (authors.len()>0 or ("funding","author_bio","correspondence","contact").any(k=>ok(get(k))))
    if have-identity{
      set page(..frame,columns:1,numbering:none)
      row([作者信息页],fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",at:center,below:20pt)
      row(meta.title,fs:18pt,pitch:25pt,font:zh-strong,weight:"bold",at:center,below:12pt)
      for a in authors{
        row(a.name,fs:12pt,pitch:18pt,font:zh-kai,weight:"bold")
        if a.affiliation_list.len()>0{row(a.affiliation_list.map(u=>u.name).filter(ok).join("；"),fs:10.5pt,pitch:16pt)}
        if ok(a.at("email",default:none)){row(a.email,fs:10.5pt,pitch:16pt)}
        if ok(a.at("name_en",default:none)){row(a.name_en,fs:10.5pt,pitch:16pt,font:latin-serif)}
      }
      pair([作者简介：],"author_bio")
      pair([联系方式：],"contact")
      pair([通信作者：],"correspondence")
      pair([基金项目：],"funding")
    }
    set page(..frame,columns:col-count)
    let full-front()=block(width:100%,front())
    if col-count==1{
      full-front()
    }else if measure(full-front(),width:473pt).height+22pt>700pt{
      set page(..frame,columns:1)
      full-front()
      set page(..frame,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,full-front())
    }
    body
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
    if named and ok(sl("acknowledgements")){row([#text(font:zh-strong)[致谢：]#sl("acknowledgements")],fs:9pt,pitch:14pt,font:zh-kai)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参考文献：],fs:9pt,pitch:15pt,font:zh-strong,above:15.25pt))
      render-bib(sl("bibliography"),size:9pt,leading:4.5pt,hanging-indent:20pt)
    }
    if ok(get("title_en")) or ok(sl("abstract-en")) or meta.keywords_en_list.len()>0{
      let endmatter=block(width:100%,english())
      let short=measure(endmatter,width:473pt).height<=240pt
      if col-count==2{
        if short{place(bottom,scope:"parent",float:true,clearance:12pt,endmatter)}
        else{set page(..frame,columns:1);english()}
      }else if short{block(width:100%,breakable:false,english())}
      else{english()}
    }
  }
}
