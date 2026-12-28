#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      p.words
      align(if p.above{center}else{left},p.captions)
    })
    if p.above{cap;align(center,p.body)}else{align(center,p.body);cap}
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let units-raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=units-raw.dedup(key:u=>u.name)
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let en-unit(u)=units-raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en{a.name_en}else{a.name}#if ids(a).len()>0{super(ids(a).join(","))}
  ]).join(if en{[, ]}else{[　]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #super(str(i+1))#if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let notes=()
  if authors.len()>0{
    let dates=(("received","收稿日期"),("revised","修回日期")).filter(((k,_))=>has(get(k))).map(((k,label))=>[#label：#get(k)])
    if dates.len()>0{notes.push([#strong[[收稿日期]] #dates.join([；])])}
    for (key,label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding","通信作者"),("contact","联系地址")){
      if has(get(key)){notes.push([#strong[[#label]] #get(key)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  set par.line(numbering:n=>text(font:latin-serif,size:8pt,str(n)),number-margin:left,number-align:right,number-clearance:12pt,numbering-scope:"document")
  show footnote.entry:set par.line(numbering:none)
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,fs:10.5pt,face:zh-serif,where:left,gap:4pt,lead:5.1pt,inset:0pt)=block(width:100%,above:gap,below:gap,inset:(x:inset),{
    set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
    align(where,c)
  })
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>"",notes.join(linebreak()))}],fs:20pt,face:zh-strong,where:center,gap:15pt,lead:3pt)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),fs:12pt,where:center)}
  if units.len()>0{row([（#addresses()）],fs:8pt,where:center,gap:8pt,lead:4pt)}
  if has(slot("abstract")){
    row([#text(font:zh-sans)[摘要]　#slot("abstract")],fs:9pt,lead:6.6pt,inset:22.7pt)
  }
  if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词]　#meta.keywords_list.join("　")],fs:9pt,lead:6.6pt,inset:22.7pt)}
  let hn(..nums)={
    let a=nums.pos()
    let b=(a.first()-1,)+a.slice(1)
    b.map(str).join(".")
  }
  set heading(numbering:hn)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,justify:false)
  show heading:set block(above:5.1pt,below:5.1pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set text(font:zh-strong)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if c.position==top{center}else{left},c))
  show figure:set block(above:5.1pt,below:5.1pt)
  set table(align:left+top)
  show table.cell:set text(size:8pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set par.line(numbering:none)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(slot("appendix")){
    let appendix-content = slot("appendix")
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
  if not meta.is_blind and has(slot("acknowledgements")){
    row([#text(font:zh-kai)[致谢]　#slot("acknowledgements")],face:zh-kai)
  }
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:5pt,align(center,text(size:12pt)[参考文献]))
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{
      set text(size:8pt,top-edge:8pt)
      set par(first-line-indent:0pt,hanging-indent:10pt,leading:5pt,spacing:5pt,justify:false)
      slot("bib_manual")
    }else{render-bib(slot("bibliography"),size:8pt,leading:5pt,hanging-indent:10pt)}
  }
  if has(get("title_en")){row(get("title_en"),fs:20pt,face:latin-serif,where:center,gap:12pt,lead:3pt)}
  if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),fs:12pt,face:latin-serif,where:center)}
  if units.any(u=>en-unit(u)!=none){row([(#addresses(en:true))],fs:8pt,face:latin-serif,where:center,gap:8pt,lead:4pt)}
  if has(slot("abstract-en")){
    block(width:100%,sticky:true,above:7pt,below:4pt,align(center,text(font:latin-serif,weight:"bold")[Abstract]))
    set text(font:latin-serif)
    slot("abstract-en")
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords]　#meta.keywords_en_list.join(", ")],face:latin-serif)}
}
