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
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(i=>numbering("①",i)).join(""))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[#numbering("①",i+1) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.6pt,spacing:7.6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:1.35pt,spacing:1.35pt,justify:true)
  let author-notes()=if not meta.is_blind{
    if has(m("funding")) or has(s("acknowledgements")){
      footnote(numbering:"①",{
        if has(m("funding")){[基金项目：#m("funding")]}
        if has(m("funding")) and has(s("acknowledgements")){parbreak()}
        if has(s("acknowledgements")){[致谢：#s("acknowledgements")]}
      })
    }
  }
  let identity-note()=if not meta.is_blind{
    let parts=people.map(a=>{
      let unit=a.affiliation_list.map(u=>u.name).join("，")
      let email=a.at("email",default:"")
      [#a.name#if a.at("corresponding",default:false){[（通信作者）]}#if has(unit){[，#unit]}#if has(email){[，E-mail: #email。]}]
    }).join([；])
    if has(parts) or has(m("author_details")){
      footnote(numbering:"①",{
        if has(parts){parts}
        if has(m("author_details")){parbreak();m("author_details")}
      })
    }
  }
  let titles(en:false)={
    if en{
      if has(m("title_en")){block(width:100%,above:8pt,below:4pt,align(center,text(font:latin-serif,size:12pt,weight:"bold",m("title_en"))))}
      if people.len()>0{
        block(width:100%,align(center,text(font:latin-serif,size:12pt,byline(en:true))))
        if has(unitline(en:true)){block(width:100%,align(center,text(font:latin-serif,size:11pt,[(#unitline(en:true))])))}
      }
    }else{
      
      block(width:100%,sticky:true,align(center,[
        #text(font:zh-strong,size:18pt,weight:"bold",meta.title)#author-notes()
        #if has(m("subtitle")){linebreak();text(font:zh-serif,size:13pt,m("subtitle"))}
      ]))
      if people.len()>0{
        block(width:100%,above:5pt,below:4pt,align(center,[#text(font:zh-serif,size:12pt,byline())#identity-note()]))
        if has(unitline()){block(width:100%,align(center,text(font:zh-serif,size:11pt,[(#unitline())])))}
      }
    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if has(content){row([#strong(if en{[Abstract: ]}else{[摘要：]})#content],font:if en{latin-serif}else{zh-serif},size:11pt,base:17pt,space:3pt)}
    if kw.len()>0{row([#strong(if en{[Key words: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:11pt,base:17pt,space:3pt)}
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    if ns.len()<=3{numbering("1.1",ns.first()-1,..ns.slice(1))}
    else if ns.len()==4{numbering("（1）",ns.last())}
    else{numbering("①",ns.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:(amount:2em,all:true),justify:false)
  show heading.where(level:1):set text(font:zh-kai,size:12pt,weight:"bold")
  show heading.where(level:1):set block(above:8.5pt,below:8.5pt,sticky:true)
  show heading.where(level:2):set text(font:zh-strong,size:12pt)
  show heading.where(level:2).or(heading.where(level:3)):set block(above:6pt,below:6pt,sticky:true)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.5pt,spacing:0pt)
  set math.equation(numbering:"(1)",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:5.25pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
  }
  titles()
  abs()
  let body-flow(c)={show footnote:n=>[（#n.body）];c}
  if has(s("introduction")){heading[引言];body-flow(s("introduction"))}
  if has(s("body")){body-flow(s("body"))}

  statement([作者贡献：],"author-contributions",size:12pt)
  statement([利益冲突：],"competing-interests",size:12pt)
  statement([伦理声明：],"ethics-statement",size:12pt)
  statement([AI使用声明：],"ai-disclosure",size:12pt)
  refs()
  titles(en:true)
  abs(en:true)
  if has(s("appendix")){body-flow(appendices(s("appendix")))}
  if not meta.is_blind{
    if has(m("contact")){row([联系方式：#m("contact")],size:11pt)}
  }
}
