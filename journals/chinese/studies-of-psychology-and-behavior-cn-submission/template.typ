#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let aa=if meta.is_blind{()}else{meta.authors}
  let all-units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all-units.dedup(key:u=>u.name)
  let en-unit(n)=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if ids.len()>0{super(ids.join(","))}]
  }).join(h(.6em))
  let row(c,size:10.5pt,font:face,strong:false,pos:center,above:5.25pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(first-line-indent:0pt,justify:pos==left,leading:5.25pt,spacing:5.25pt)
    align(pos,text(c,font:font,size:size,weight:if strong{"bold"}else{"regular"}))
  })
  let margins=(x:48.2pt,top:76.55pt,bottom:59.5pt)
  set document(title:meta.title,author:aa.map(a=>a.name))
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  if aa.len()>0{
    set page(paper:"a4",margin:margins,numbering:none,header:none,footer:none)
    row(meta.title,size:15pt,font:sans,strong:true,above:10pt,below:13pt)
    row(names())
    for (i,u) in units.enumerate(){row([（#(i+1) #u.name）])}
    if has(g("title_en")){row(g("title_en"),size:15pt,font:latin-serif,strong:true,above:22pt,below:10pt)}
    if aa.any(a=>has(a.at("name_en",default:""))){row(names(english:true),font:latin-serif)}
    for (i,u) in units.enumerate(){let e=en-unit(u.name);if e!=none{row([(#(i+1) #e.name_en)],font:latin-serif)}}
    let corr=aa.filter(a=>a.at("corresponding",default:false))
    if corr.len()>0{row([通讯作者：#corr.map(a=>a.name).join("、")],pos:left,above:20pt)}
    if has(g("corresponding_phone")){row([通讯作者电话：#g("corresponding_phone")],pos:left)}
    let mail=if has(g("corresponding_email")){g("corresponding_email")}else{corr.map(a=>a.at("email",default:"")).filter(has).join("；")}
    if has(mail){row([通讯作者邮箱：#mail],pos:left)}
    if has(g("postal_address")){row([通讯地址：#g("postal_address")],pos:left)}
    if has(g("funding")){row([基金项目：#g("funding")],pos:left)}
    if has(g("author_bio")){row([第一作者简介],size:15pt,font:sans,strong:true,above:28pt);row(g("author_bio"),pos:left)}
    if has(g("corresponding_bio")){row([通讯作者简介],size:15pt,font:sans,strong:true,above:25pt);row(g("corresponding_bio"),pos:left)}
  }
  set page(paper:"a4",margin:margins,numbering:"1",number-align:center+bottom,footer-descent:20pt,header:none)
  counter(page).update(1)
  set footnote.entry(separator:line(length:42mm,stroke:.5pt),clearance:7pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:face,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  row(meta.title,size:15pt,font:sans,strong:true,above:10pt,below:8pt)
  if has(s("abstract")){row([#text(font:sans,weight:"bold")[摘 要] #s("abstract")],pos:left)}
  if meta.keywords_list.len()>0{row([#text(font:sans,weight:"bold")[关键词] #meta.keywords_list.join("，")],pos:left)}
  if has(g("classification")){row([分类号 #g("classification")],pos:left)}
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n.pos())}else{[]})
  show heading:h=>block(width:100%,sticky:true,above:if h.level==1{11pt}else{5.25pt},below:5.25pt,{
    set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
    text(h,font:if h.level==1{sans}else{face},size:if h.level==1{12pt}else{10.5pt},weight:if h.level<=2{"bold"}else{"regular"})
  })
  set figure(gap:5.25pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
    text(c,size:10.5pt,font:face,weight:"bold")
  }))
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.5pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.8pt),t))
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let tr={show block:x=>if x.body.func()!=align{x.body};tail}
      let note={show block:x=>if x.body.func()==align{align(left,x.body.body)};tail}
      block(width:100%,above:10pt,below:10pt,breakable:true,{
        block(width:100%,sticky:true,below:5.25pt,{f.caption;align(center,tr)})
        {show block:set block(breakable:true);t}
        note
      })
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left)}
  if has(s("bibliography")){
    row([参考文献],font:sans,strong:true,pos:left,above:12pt)
    let entries=slots.at("bib_entries",default:())
    let marked=g("meta_analysis_keys").split(regex("[\\s,，;；]+")).filter(has)
    if entries.any(e=>e.key in marked){row([\* 表示元分析所用文献],pos:left)}
    let sorted=if entries.any(e=>e.label!=none){entries}else{entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)}
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let items=sorted.map(e=>{
      let v=corrections.find(x=>x.first()==e.key)
      if v!=none{e.insert("body",text(v.last()))}
      if e.key in marked{e.insert("body",[\*#e.body])}
      e
    })
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
    if items.len()>0{oni-bib-default(mode:"hanging",entries:items,leading:5.25pt,entry-spacing:5.25pt)}
  }
  if has(g("title_en")){row(g("title_en"),size:14pt,font:latin-serif,above:18pt,below:10pt,sticky:true)}
  if has(s("abstract-en")){row([#text(font:latin-serif,weight:"bold")[Abstract]],font:latin-serif,pos:left,sticky:true);row(s("abstract-en"),font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([#text(font:latin-serif,weight:"bold")[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif,pos:left)}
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
}
