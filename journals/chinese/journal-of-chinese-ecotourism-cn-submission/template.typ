#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false){super(sym.ast)}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[#(i+1). ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cor=people.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:.15em,spacing:.15em,justify:true)
  set footnote(numbering:page-footnotes("①"))
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  let front-note()={
    let notes=()
    if not meta.is_blind{
      
      if has(m("author_bio")){notes.push([第一作者：#m("author_bio")])}
      for a in cor{notes.push([*通讯作者：* #a.name#if has(m("corresponding_bio")){[，#m("corresponding_bio")]}#if has(a.at("email",default:"")){[ E-mail: #a.email]}])}
    }
    let f=m(if meta.is_blind{"funding_blind"}else{"funding"})
    
    if has(f){notes.push([基金项目：#f])}
    
    if notes.len()>0{footnote(numbering:_=>[],notes.join(parbreak()))}
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:14pt,base:19pt,bold:true,sticky:true,space:4pt)
      if has(m("subtitle_en")){row(m("subtitle_en"),font:latin-serif,size:14pt,base:18pt)}
      row([#byline(en:true)#if cor.len()>0{footnote(numbering:_=>[1],cor.map(a=>[*Corresponding author:* #a.name_en#if has(a.at("email",default:"")){[. E-mail: #a.email]}]).join(parbreak()))}],font:latin-serif,size:10.5pt,base:14pt)
      if people.len()>0 and has(unitline(en:true)){row(unitline(en:true),font:latin-serif,size:7.5pt,base:11pt)}
    }else{
      row([#meta.title#front-note()],font:zh-strong,size:18pt,base:23pt,bold:true,sticky:true,space:4pt)
      if has(m("subtitle")){row(m("subtitle"),font:zh-strong,size:14pt,bold:true,base:19pt)}
      row(byline(),font:zh-fangsong,size:12pt,base:16pt)
      if people.len()>0 and has(unitline()){row(unitline(),size:7.5pt,base:11pt)}
    }
  }
  let abs(en:false)={
    let raw=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    let f=if en{latin-serif}else{zh-serif}
    let z=if en{10.5pt}else{9pt}
    if has(raw){row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[Abstract: ]}else{[摘要: ]})#raw],font:f,size:z,base:z*1.15,space:2pt)}
    if kw.len()>0{row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[Keywords: ]}else{[关键词: ]})#kw.join(if en{"; "}else{"；"})],font:f,size:z,base:z*1.15)}
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:(..args)=>{let ns=args.pos();if ns.len()>=4{numbering("（1）",ns.last())}else{numbering("1.1.1",..ns)}})
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  show heading.where(level:1):set block(above:16pt,below:16pt)
  show heading.where(level:3):set block(above:3.6pt,below:3.6pt)
  show heading.where(level:4):set block(above:0pt,below:0pt)
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    if p.kind==image{
      p.body
      if p.note!=none{block(width:100%,above:3pt,align(center,text(font:zh-serif,size:7.5pt,p.note)))}
      p.captions
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:2pt)
  set math.equation(numbering:"（1）",supplement:[式])
  let appendices(doc)={
    heading(numbering:none)[附录]
    doc
  }
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none,level:2)[参考文献 (References)]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:7.5pt,leading:2pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,[#sym.bracket.l#v#sym.bracket.r])])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:7.5pt,leading:2pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:7.5pt,leading:2pt,hanging-indent:2em)}
  }
  titles();abs()
  if has(s("introduction")){s("introduction")}
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("appendix")){appendices(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢]#h(1em)#s("acknowledgements")],size:10.5pt,space:2pt)}
  statement([作者贡献：],"author-contributions",size:10.5pt)
  statement([利益冲突：],"competing-interests",size:10.5pt)
  statement([伦理声明：],"ethics-statement",size:10.5pt)
  statement([AI使用声明：],"ai-disclosure",size:10.5pt)
  refs()
  titles(en:true);abs(en:true)
  if has(s("supplement")){heading(numbering:none)[补充材料];s("supplement")}
}
