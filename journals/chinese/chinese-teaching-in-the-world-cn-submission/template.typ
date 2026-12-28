#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let fs=11pt
  let pitch=18pt
  let lead=pitch - fs
  let units=authors.map(a=>a.affiliation_list).flatten().dedup()
  let mark(a)=a.affiliation_list.map(u=>{
    let i=units.position(x=>x==u)
    if i!=none{str(i+1)}
  }).filter(x=>x!=none).dedup().join(",")
  let author-line(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>[
    #if en{a.at("name_en",default:a.name)}else{a.name}#if units.len()>1 and mark(a)!=""{super(mark(a))}
  ]).join(h(1.4em))
  let unit-line(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1{super(str(i+1))}#if en{u.at("name_en",default:u.name)}else{u.name}
  ]).join(h(1em))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:65.5pt,right:65.5pt,top:67pt,bottom:67pt),numbering:none,footer:context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},counter(page).display("1")))
  set text(font:zh-serif,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let num(..n)={
    let p=n.pos()
    if p.len()==1{[#numbering("一",p.first())、#h(.5em)]}
    else{[#p.map(str).join(".")#h(.5em)]}
  }
  set heading(numbering:num)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},text(font:if h.level==1{zh-sans}else{zh-serif},weight:"bold",size:if h.level==1{12pt}else{fs},[#n#h.body])))
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(gap:4pt,clearance:9pt,separator:line(length:25%,stroke:.3pt))
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  let centered(c,font:zh-serif,size:fs,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead)
    c
  }))
  centered([#meta.title#if authors.len()>0 and g("funding")!=""{footnote(numbering:n=>text("*"))[基金项目：#g("funding")]}],size:22pt,weight:"bold",gap:pitch)
  if authors.len()>0 and g("funding")!=""{counter(footnote).update(0)}
  if authors.len()>0{
    centered(author-line(),font:zh-kai,size:14pt,gap:lead)
    if units.len()>0{centered(unit-line(),font:zh-kai,size:10pt,gap:lead)}
  }
  if has("abstract") or meta.keywords_list.len()>0{
    block(width:100%,above:pitch,below:pitch,pad(x:24pt,{
      set text(size:9.5pt,top-edge:9.5pt)
      set par(leading:7pt,spacing:7pt,first-line-indent:0pt,justify:true)
      if has("abstract"){[#text(font:zh-sans,weight:"bold")[提要]#h(.5em)#s("abstract")]}
      if meta.keywords_list.len()>0{parbreak();[#text(font:zh-sans,weight:"bold")[关键词]#h(.5em)#meta.keywords_list.join("　")]}
    }))
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:11pt,weight:"bold")[参考文献])
    render-bib(s("bibliography"),size:9.5pt,leading:5pt,entry-spacing:4pt,hanging-indent:2em)
  }
  if has("appendix"){{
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
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or (not meta.is_blind and (g("author_bio")!="" or g("contact")!="" or has("acknowledgements"))){
    pagebreak(weak:true)
    set text(font:latin-serif,size:10.5pt,top-edge:10.5pt)
    set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:1em,all:true))
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:14pt,weight:"bold",gap:pitch)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){centered(author-line(en:true),font:latin-serif,size:11pt)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))){centered(unit-line(en:true),font:latin-serif,size:10pt)}
    if has("abstract-en"){[#strong[Abstract ]#s("abstract-en")];parbreak()}
    if meta.keywords_en_list.len()>0{[#strong[Keywords ]#meta.keywords_en_list.join(", ")];parbreak()}
    if not meta.is_blind{
      set text(font:zh-serif,size:9.5pt,top-edge:9.5pt)
      if g("author_bio")!=""{block(width:100%,above:pitch,below:lead,sticky:true,strong[作者简介]);g("author_bio");parbreak()}
      if g("contact")!=""{[联系方式：#g("contact")];parbreak()}
      if has("acknowledgements"){[致谢：#s("acknowledgements")]}
    }
  }
}
