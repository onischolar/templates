#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:[])!=[]
  let get(k)=meta.at(k,default:"")
  let au(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let printed(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))
  let fund-marker(n)=""
  let circle-number(n)=if n <= 20 {str.from-unicode(0x245f + n)}else if n <= 35 {str.from-unicode(0x3250 + n - 20)}else if n<=50{str.from-unicode(0x32b0 + n - 35)}else{box(circle(stroke:.45pt,inset:1pt,text(size:.75em,str(n))))}
  set footnote(numbering:n=>{
    let offset=if named and get("funding")!="" {1} else {0}
    circle-number(calc.max(1,n - offset))
  })
  show footnote.entry:set text(font:serif,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let pre=if it.numbering==none or plain(it.body).match(regex("^(?:[0-9]+(?:[.．][0-9]+)*[.．]?[ \\u3000]+|[一二三四五六七八九十]+[、.．]|[（(][一二三四五六七八九十0-9]+[）)])"))!=none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.6em)]}
    printed(pre+it.body,font:sans,size:if it.level==1{14pt}else if it.level==2{12pt}else{11pt},weight:"bold",above:6pt,below:6pt,keep:true)
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let table-extra(c,notes)={
    set figure.caption(position:top)
    show block.where(above:.35em):x=>if (x.body.func()==align)==notes{
      printed(x.body,font:if notes{serif}else{latin-serif},size:if notes{9pt}else{10.5pt},place:if notes{left}else{center},keep:not notes)
    }
    c
  }
  show figure.where(kind:table):f=>context{
    let contents=f.body.at("children",default:())
    let generated=contents.len()==2 and contents.last().func()==(context []).func()
    let units=get("table_units").split("\n")
    if f.caption!=none{
      let n=f.caption.counter.get().first()
      let unit=units.at(n - 1,default:"")
      block(above:8pt,below:8pt,breakable:true,{
        block(sticky:true,{
          f.caption
          if generated{table-extra(contents.last(),false)}
          if unit!=""{printed(unit,size:9pt,place:right,keep:true)}
        })
        if generated{contents.first();table-extra(contents.last(),true)}else{f.body}
      })
    }else{f}
  }
  set table(inset:(x:4pt,y:3pt),stroke:none)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let header=t.children.first(default:none)
    if header!=none and header.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.85pt),..header.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt)))
    }else{t}
  }
  let foot=if named{get("funding")}else{""}
  printed([#meta.title#if foot!=""{footnote([基金项目：#foot],numbering:fund-marker)}],font:sans,weight:"bold",size:18pt,place:center,below:6pt,keep:true)
  if get("subtitle")!=""{printed([——#get("subtitle")],size:14pt,place:center,below:6pt)}
  let units=authors.map(a=>au(a,"affiliation")).flatten().dedup()
  let affiliation-numbers(a)=if units.len() < 2{""}else{au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")}
  let people(english:false)={
    let key=if english{"name_en"}else{"name"}
    let displayed=authors.filter(a=>a.at(key,default:"")!="")
    if displayed.len()>0{
      printed(displayed.map(a=>[#a.at(key)#if affiliation-numbers(a)!=""{super(affiliation-numbers(a))}]).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},place:center,below:4pt)
      for (i,u) in units.enumerate(){
        let v=if not english{u}else{displayed.map(a=>{
          let j=au(a,"affiliation").position(x=>x==u)
          if j==none{""}else{au(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")}
        if v!=none{ printed([#if units.len()>1{[#(i+1). #h(.25em)]}#v],font:if english{latin-serif}else{serif},size:10.5pt,place:center) }
      }
    }
  }
  people()
  if has("abstract"){printed([*摘要：*#slots.abstract],size:10.5pt,above:6pt)}
  if meta.keywords_list.len()>0{printed([*关键词：*#meta.keywords_list.join("；")],size:10.5pt,below:6pt)}
  if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:6pt,keep:true)}
  if get("subtitle_en")!=""{printed([—#get("subtitle_en")],font:latin-serif,place:center)}
  people(english:true)
  if has("abstract-en"){printed([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10.5pt,above:4pt)}
  if meta.keywords_en_list.len()>0{printed([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  slots.body
  if named and has("acknowledgements"){printed(slots.acknowledgements,size:10.5pt,above:6pt)}
  if slots.bibliography not in (none,[]){
    printed([参考文献],font:sans,weight:"bold",above:6pt,below:4pt,keep:true)
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if has("appendix"){
    let appendix-content = slots.appendix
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
}
