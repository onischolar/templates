#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let p(x)=x not in (none,[],(),"")
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let alls=authors.map(a=>a.affiliation_list).flatten().filter(u=>p(u.name))
  let units=alls.dedup(key:u=>u.name)
  let label(u)=str(units.position(x=>x.name==u.name)+1)
  let enunit(u)=alls.find(x=>x.name==u.name and p(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or p(a.at("name_en",default:""))).map(a=>{
    let indices=a.affiliation_list.filter(u=>p(u.name)).map(label).dedup()
    [#if en{a.name_en}else{a.name}#text(font:latin-serif)[#if units.len()>1 and indices.len()>0{super(indices.join(","))}#if a.at("corresponding",default:false){super("**")}]]
  }).join(", ")
  let addresses(en:false)=units.filter(u=>not en or enunit(u)!=none).map(u=>[
    #if units.len()>1{[#label(u). ]}#if en{enunit(u).name_en}else{u.name}
  ]).join("; ")
  let row(c,fs:9pt,pitch:14pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt,sticky:false)=if p(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,pitch - fs),spacing:calc.max(0pt,pitch - fs),justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,header:none,footer:none,numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  set footnote.entry(indent:0pt,gap:2pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let contact=if p(g("corresponding")){g("corresponding")}else{
    corr.map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("; ")
  }
  let notes=(
    if named and p(g("funding")){[\* #g("funding")]},
    if named and p(contact){[\*\*通信作者: #contact]},
    if named and p(g("author_bio")){g("author_bio")},
    if p(g("received_date")) or p(g("accepted_date")){[
      #if p(g("received_date")){[收稿日期: #g("received_date") ]}
      #if p(g("accepted_date")){[接受日期: #g("accepted_date")]}
    ]},
    if named and p(g("funding_en")){text(font:latin-serif)[\* #g("funding_en")]},
    if named and p(g("corresponding_en")){text(font:latin-serif)[\*\*Corresponding author: #g("corresponding_en")]},
    if p(g("received_date")) or p(g("accepted_date")){text(font:latin-serif)[
      #if p(g("received_date")){[Received #g("received_date") ]}
      #if p(g("accepted_date")){[; accepted #g("accepted_date")]}
    ]}
  ).filter(p)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}#if named and p(g("funding")){super("*")}],fs:20pt,pitch:24pt,weight:"bold",at:center,above:10pt,below:10pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),fs:14pt,pitch:21pt,font:zh-kai,at:center,below:4pt,sticky:true)}
  if units.len()>0{row([(#addresses())],fs:8.5pt,at:center,below:10pt,sticky:true)}
  if p(s("abstract")){row([#text(font:zh-serif,weight:"bold")[摘 要: ]#s("abstract")],font:zh-fangsong)}
  if meta.keywords_list.len()>0{row([#text(font:zh-serif,weight:"bold")[关键词: ]#meta.keywords_list.join("; ")],font:zh-fangsong)}
  if p(g("classification")) or p(g("osid")){
    row([#if p(g("classification")){[中图分类号: #g("classification") ]}
      #if p(g("osid")){[开放科学码(OSID): #g("osid")]}],fs:9pt)
  }
  if p(g("title_en")){row(g("title_en"),fs:14pt,pitch:21pt,font:latin-serif,weight:"bold",at:center,above:12pt,below:4pt,sticky:true)}
  if authors.any(a=>p(a.at("name_en",default:""))){row(names(en:true),fs:10.5pt,pitch:15pt,font:latin-serif,at:center,sticky:true)}
  if units.any(u=>enunit(u)!=none){row([(#addresses(en:true))],fs:8.5pt,font:latin-serif,at:center,below:8pt,sticky:true)}
  if p(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if p(s("body")){v(5pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(sticky:true,above:5pt,below:5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure:set block(above:7pt,below:7pt)
  set figure(gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:center+top,inset:(x:3pt,y:2pt))
  show table:set text(font:zh-serif,size:7.5pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if p(s("body")){
    show heading.where(level:1):h=>if h.body in ([引言],[前言],[绪论],[Introduction]){counter(heading).update(0)}else{h}
    s("body")
  }
  if p(s("appendix")){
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
  if named and p(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if p(s("bibliography")){
    heading(numbering:none)[参考文献 References]
    let ov=g("reference_text").split("\n").map(l=>l.split("｜")).filter(l=>l.len()==2 and p(l.last()))
    if ov.len()>0 and slots.bib_entries.len()>0{
      let entries=slots.bib_entries.map(e=>{
        let o=ov.find(l=>l.first()==e.key)
        if o!=none{e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        e
      })
      set text(size:9pt)
      render-bib(s("bib_manual"),size:9pt,leading:5pt)
      oni-bib-default(entries:entries,leading:5pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:5pt)}
  }
  if p(s("other")){s("other")}
}
