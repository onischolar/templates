
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let plain(c,fs:12pt,pitch:23.4pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:hang,leading:pitch - fs,spacing:pitch - fs,justify:edge==left)
      align(edge,c)
    })
  }
  let note(tag,k,en:false,private:false)=if m(k)!="" and (not private or not blind){
    plain([#strong(tag)#m(k)],font:if en{latin-serif}else{cn})
  }
  let registry=meta.at("affiliations",default:())
  let unit-names=registry.map(x=>x.name)
  let split(s)=if s==""{()}else if s in unit-names{(s,)}else{
    let first=unit-names.sorted(key:x=>-x.len()).find(x=>s.starts-with(x+", "))
    if first==none{s.split(regex("[;；] *")).filter(x=>x!="")}else{(first,)+split(s.slice(first.len()+2))}
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let us=authors.map(units).flatten().dedup()
  let bylines(en:false)=if authors.len()>0{
    let nn=if en{"name_en"}else{"name"}
    let corr=m("corresponding").split(regex("[，,] *"))
    let nnames=authors.enumerate().map(((i,a))=>{
      let n=a.at(nn,default:"")
      let ix=units(a).dedup().map(u=>str(us.position(x=>x==u)+1))
      let mark=ix.join(",")+(if str(i+1) in corr{ "*"}else{""})
      if n!=""{
        let nice=if not en and n.clusters().len()==2 and n.contains(regex("^\\p{Han}{2}$")){n.clusters().join("　")}else{n}
        [#nice#if mark!=""{super(mark)}]
      }
    }).filter(x=>x!=none)
    if nnames.len()>0{plain(nnames.join(if en{", "}else{"，"}),font:cn,edge:center)}
    for (i,u) in us.enumerate(){
      let provided=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let txt=if not en{u}else if provided!=none{provided.name_en}else{
        authors.map(a=>{
          let ix=units(a).position(x=>x==u)
          if ix==none{""}else{a.at("affiliation_list",default:()).find(x=>x.name==u).at("name_en",default:"")}
        }).find(x=>x!="")
      }
      if txt not in ("",none){plain([#(i+1). #txt],font:if en{latin-serif}else{cn},style:"normal")}
    }
  }
  let abstract(en:false)={
    let datum=s(if en{"abstract-en"}else{"abstract"})
    let a=("objective","methods","results","conclusions").zip(if en{
      ("Objective","Methods","Results","Conclusion")
    }else{("目的","方法","结果","结论")}).map(((k,label))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if c!=[]{[ #strong(label)#h(.55em)#c ]}
    }).filter(x=>x!=none)
    let body=if a.len()>0{a.join([ ])}else{datum}
    if body!=[]{plain([#strong(if en{[Abstract: ]}else{[摘要：]})#body])}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,header:none,footer:none)
  let fs=10.5pt
  let step=18pt
  set text(font:cn,size:fs,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:step - fs,spacing:step - fs,first-line-indent:(amount:fs*2,all:true),justify:true)
  show footnote.entry:set text(font:cn,size:fs)
  show footnote.entry:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  plain(meta.title,fs:16pt,pitch:24pt,weight:"bold",edge:center)
  bylines()
  if not blind{
    note([第一作者简介：],"biography")
    note([通讯作者：],"contact")
    note([基金项目：],"funding")
    note([专利号：],"patent")
  }
  abstract()
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  if m("title_en")!=""{v(6pt);plain(m("title_en"),weight:"bold",edge:center)}
  bylines(en:true)
  abstract(en:true)
  if meta.keywords_en_list.len()>0{plain([#strong[Key words: ]#meta.keywords_en_list.join("；")])}
  if s("abstract")!=[] or s("abstract-en")!=[]{v(6pt)}
  let body=slots.body
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([前言],[绪论],[引言],[Introduction])
  set heading(numbering:(..a)=>{
    let p=a.pos();let n=p.first() - if intro{1}else{0}
    if intro and p.len()==1 and n==0{[]}
    else if p.len()<=3{numbering("1.1",n,..p.slice(1))}
    else{numbering("（1）",p.last())}
  })
  show heading:t=>context {
    let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==first.body){
      block(sticky:true,above:if t.depth==1{7pt}else{4pt},below:3pt,plain([#if n!=[]{[#n#h(.999em)]}#t.body],weight:"bold"))
    }
  }
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  set table(stroke:none,inset:(x:2.2pt,y:2.4pt),align:center)
  show table:set text(size:fs,font:cn)
  show table:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  let records(k,n)=m(k).split("
").map(x=>x.split("｜")).filter(x=>x.len()==2 and x.first()==str(n))
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show figure.where(kind:image):set block(breakable:true)
  show figure.where(kind:image):f=>{
    show grid:g=>block(breakable:false,sticky:true,g)
    show figure.caption.where(position:bottom):c=>context block(width:100%,breakable:true,{
      for r in records("figure_notes",num(f)){plain(r.last(),edge:center)}
      show block.where(above:.35em):v=>if v.body.func()==align{v}else{
        plain([Fig. #num(f) #v.body],edge:center)
      }
      c
    })
    f
  }
  show figure.where(kind:table):f=>{
    let seq=f.body.at("children",default:())
    let paired=seq.len()==2 and seq.first().func()==table
    show block.where(above:.35em):v=>if not paired or v.body.func()==align{v}
    show table:t=>{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        for r in records("table_units",num(f)){plain(r.last(),edge:right)}
        let caption=table.cell(colspan:head.children.len(),inset:0pt,context if paired and here().page()==f.location().page(){
          show block.where(above:.35em):v=>if v.body.func()!=align{plain([Table #num(f) #v.body],edge:center)}
          seq.last()
        })
        table(columns:t.columns,align:t.align,table.header(caption,table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
      }else{t}
    }
    f
    context{for r in records("table_notes",num(f)){plain(r.last(),edge:center)}}
  }
  body
  if s("appendix")!=[]{
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not blind and s("acknowledgements")!=[]{plain([#strong[致谢：]#s("acknowledgements")])}
  if slots.bibliography not in (none,[],[ ]){
    block(sticky:true,plain([参考文献],weight:"bold",edge:center))
    let r=m("reference_translation").split("\n").map(s=>s.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries.map(e=>{
      let q=r.find(x=>x.first()==e.key)
      if e.lang=="zh" and q!=none{e.insert("body",[#e.body#linebreak()#text(q.last(),font:latin-serif)])}
      e
    }),leading:step - fs,entry-spacing:step - fs)}}
  }
}
