#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten()
  let orgs=units.map(u=>u.name).filter(has).dedup()
  let enunit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let ns=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup()
    if has(n){[#n#if ns.len()>0 or a.at("corresponding",default:false){super([#ns.join(",")#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=orgs.enumerate().filter(((i,n))=>not en or enunit(n)!=none).map(((i,n))=>[
    #[#(i+1). ]#if en{enunit(n).name_en}else{n}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let front(c,size:12pt,font:zh-serif,weight:"regular",style:"normal",where:left,sticky:false,above:4pt,below:4pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
      align(where,c)
    })
  }
  let note-label(n)=label("modern-edu-note-"+str(n))
  let marker(n)=if n<=50{numbering("①",n)}else{
    box(baseline:18%,circle(radius:.63em,stroke:.45pt,fill:none,inset:0pt,align(center+horizon,text(size:.76em,str(n)))))
  }
  set footnote(numbering:marker)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),marker(n)))
  }
  if has(m("editorial_statement")){front(m("editorial_statement"),size:10.5pt)}
  front(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,above:8pt,below:8pt)
  if people.len()>0{front(byline(),size:12pt,where:center,sticky:true)}
  if orgs.len()>0{front([（#addresses()）],size:10.5pt,where:center,sticky:true)}
  if named and has(m("author_bio")){front([作者简介：#m("author_bio")],size:10.5pt)}
  if named and has(m("funding")){front([基金项目：#m("funding")],size:10.5pt)}
  if has(s("abstract")){front([#text(font:zh-strong)[摘　要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if has(m("classification")){front([中图分类号：#m("classification")],size:10.5pt)}
  let body = s("body")
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}else if n.len()==2{numbering("1.",n.last())}else if n.len()==3{numbering("（1）",n.last())}else{numbering("a.",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular",top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(body){body}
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
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  context {
    let notes=query(footnote)
    if notes.len()>0{
      front([注释],size:10.5pt,font:zh-strong,weight:"bold",sticky:true,above:8pt)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.7em,leading:5pt,spacing:5pt)
          [#marker(n)#note-label(n) #f.body]
        })
      }
    }
  }
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([参考文献],font:zh-strong,size:11pt,weight:"bold",sticky:true,above:8pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")) or has(s("abstract-en")){v(9pt)}
    if has(m("title_en")){front(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:6pt)}
    if has(byline(en:true)){front(byline(en:true),size:11pt,font:latin-serif,where:center,sticky:true)}
    if orgs.any(n=>enunit(n)!=none){front([（#addresses(en:true)）],size:10.5pt,font:latin-serif,where:center)}
    if has(s("abstract-en")){front([#strong[Abstract: ]#s("abstract-en")],size:10.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif)}
  }
  if named and has(m("corresponding_bio")){front([联系方式：#m("corresponding_bio")],size:10.5pt)}
  if named {
    let contacts=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if contacts.len()>0{front([电子邮箱：#contacts.join([；])],size:10.5pt)}
  }
}
