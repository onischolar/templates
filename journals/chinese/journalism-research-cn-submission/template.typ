#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let face=(..zh-serif,..latin-serif).dedup()
  let units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).dedup(key:u=>u.name)
  let sans=(..zh-sans,..latin-sans).dedup()
  let row(c,size:10.5pt,font:face,weight:"regular",pos:center,above:5.5pt,below:5.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let mark(i)=[\[#i\]]
  let ank(i)=label("xwdx-note-"+str(i))
  let end-c=counter("xwdx-endnotes")
  let note-show(n)={
    end-c.step()
    context{
      let i=end-c.get().first()
      [#metadata((i,n.body)) <xwdx-note>#super(link(ank(i),mark(i)))]
    }
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom,footer-descent:19pt,header:context if counter(page).get().first()==1 and not named{align(right,text(size:10.5pt)[专投《新闻大学》])})
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.3pt,spacing:8.3pt,justify:true)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  row(meta.title,size:24pt,font:face,weight:"bold",above:14pt,below:12pt)
  if aa.len()>0{
    row(aa.map(a=>{
      let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
      [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    }).join(h(1em)),font:(..zh-fangsong,..latin-serif),size:13pt,above:6pt,below:5pt)
    if units.len()>0{row(units.enumerate().map(((i,u))=>[（#if units.len()>1{[#(i+1) ]}#u.name）]).join(linebreak()),size:9pt)}
    if has(g("doi")){row([DOI: #g("doi")],size:9pt,pos:left)}
  }
  {
    show footnote:n=>note-show(n)
    if has(s("abstract")){row([#text(weight:"bold")[【摘要】]#s("abstract")],size:10.5pt,pos:left)}
    if meta.keywords_list.len()>0{row([#text(weight:"bold")[【关键词】]#meta.keywords_list.join("；")],size:10.5pt,pos:left)}
    if has(g("classification")) or has(g("document_code")){row([
      #if has(g("classification")){[【中图分类号】#g("classification")]}
      #if has(g("document_code")){h(1em);[【文献标识码】#g("document_code")]}
    ],size:10.5pt,pos:left)}
    let hnum(..n)={let a=n.pos();let i=a.last()
      if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}else if a.len()==3{[#i. ]}else{[（#i）]}
    }
    set heading(numbering:hnum)
    show heading:h=>block(width:100%,sticky:true,above:11pt,below:8pt,{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(if h.level==1{center}else{left},text(h,font:if h.level==1{(..zh-fangsong,..latin-serif)}else{face},size:if h.level==1{13pt}else{11pt},weight:"bold"))
    })
    show quote.where(block:true):q=>block(width:100%,above:7pt,below:7pt,{
      set text(font:(..zh-fangsong,..latin-serif),size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
      pad(x:2em,q.body)
      if q.attribution!=none{align(right,q.attribution)}
    })
    set figure(gap:6pt,placement:none)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      text(c,size:10.5pt)
    }))
    set table(stroke:.5pt,align:left+top,inset:(x:3pt,y:2pt))
    show table:set text(size:10.5pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
    show table:t=>align(center,block(breakable:true,t))
    show figure.where(kind:table):f=>context{
      let bits=f.body.fields().at("children",default:(f.body,))
      let t=bits.first()
      if f.caption==none or t.func()!=table{f}
      else{
        let tail=bits.slice(1).join()
        let tr={show block:x=>if x.body.func()!=align{x.body};tail}
        let note={show block:x=>if x.body.func()==align{align(left,x.body.body)};tail}
        let compact=t.children.len()<=9
        block(width:100%,above:12pt,below:12pt,breakable:not compact,{
          block(width:100%,sticky:true,below:6pt,{f.caption;align(center,tr)})
          {show block:set block(breakable:true);t}
          note
        })
      }
    }
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
    if has(s("appendix")){
    let appendix-content = s("appendix")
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
    if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left,size:10.5pt)}
  }
  if named {
    if has(g("author_bio")){row([【作者简介】#g("author_bio")],size:9pt,pos:left)}
    if has(g("funding")){row([【基金项目】#g("funding")],size:9pt,pos:left)}
    if has(g("contact_phone")){row([联系电话：#g("contact_phone")],size:9pt,pos:left)}
    if has(g("contact_email")){row([邮箱：#g("contact_email")],size:9pt,pos:left)}
  }
  context{
    let ns=query(<xwdx-note>)
    if ns.len()>0{
      block(width:100%,sticky:true,above:15pt,below:8pt,text(font:sans,weight:"bold")[注释：])
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
      for n in ns{
        let (i,b)=n.value
        par([#metadata(none)#ank(i)#link(n.location(),mark(i)) #b])
      }
    }
  }
  if has(s("bibliography")){
    set par(justify:false)
    block(width:100%,sticky:true,above:12pt,below:8pt,text(font:sans,weight:"bold")[参考文献：])
    let entries=slots.at("bib_entries",default:())
    let sorted=if entries.any(e=>e.label!=none){entries}else{entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang=="ja").sorted(key:e=>e.order)+entries.filter(e=>e.lang not in ("zh","ja")).sorted(key:e=>e.order)}
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let items=sorted.map(e=>{let v=corrections.find(x=>x.first()==e.key);if v!=none{e.insert("body",text(v.last()))};e})
    render-bib(slots.at("bib_manual", default: none),size:9pt,leading:5.5pt,entry-spacing:4pt)
    if items.len()>0{oni-bib-default(mode:"hanging",entries:items,leading:5.5pt,entry-spacing:4pt)}
  }
  if has(g("title_en")){row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",above:12pt,sticky:has(s("abstract-en")) or meta.keywords_en_list.len()>0)}
  if named and aa.any(a=>has(a.at("name_en",default:""))){row(aa.filter(a=>has(a.at("name_en",default:""))).map(a=>a.name_en).join(", "),font:latin-serif,sticky:has(s("abstract-en")) or meta.keywords_en_list.len()>0)}
  if has(s("abstract-en")){show footnote:n=>note-show(n);row([\[Abstract\] #s("abstract-en")],size:11pt,font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([\[Keywords\] #meta.keywords_en_list.join("; ")],size:11pt,font:latin-serif,pos:left)}
}
