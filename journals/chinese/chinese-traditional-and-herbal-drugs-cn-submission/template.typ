#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let old=false
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let plain(c,fs:10.5pt,pitch:18pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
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
  let units(a)=split(a.at("affiliation",default:""))
  let us=authors.map(units).flatten().dedup()
  let bylines(en:false)=if authors.len()>0{
    let nn=if en{"name_en"}else{"name"}
    let corr=m("corresponding").split(regex("[，,] *"))
    let nnames=authors.enumerate().map(((i,a))=>{
      let n=a.at(nn,default:"")
      let ix=units(a).dedup().map(u=>str(us.position(x=>x==u)+1))
      let mark=ix.join(",")+(if str(i+1) in corr and (not en or old){ "*"}else{""})
      if n!=""{
        let nice=if en and not old and n.contains(" "){let q=n.split(" ");upper(q.first())+" "+q.slice(1).join(" ")}else if not en and n.clusters().len()==2 and n.contains(regex("^\\p{Han}{2}$")) and old{n.clusters().join("　")}else{n}
        [#nice#if mark!=""{super(mark)}]
      }
    }).filter(x=>x!=none)
    if nnames.len()>0{plain(nnames.join(if en{", "}else{"，"}),font:cn,edge:center)}
    for (i,u) in us.enumerate(){
      let provided=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let txt=if not en{u}else if provided!=none{provided.name_en}else{
        authors.map(a=>{
          let ix=units(a).position(x=>x==u)
          if ix==none{""}else{a.at("affiliation_en",default:"").split(regex("[;；] *")).at(ix,default:"")}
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
      if c!=[]{[ #if not old{strong(label);h(.55em)}#c ]}
    }).filter(x=>x!=none)
    let body=if a.len()>0{a.join([ ])}else{datum}
    if body!=[]{plain([#strong(if en{[Abstract: ]}else{[摘要：]})#body])}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,header:none,footer:none)
  let fs=if old{12pt}else{10.5pt}
  let step=if old{23.4pt}else{18pt}
  set text(font:cn,size:fs,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:step - fs,spacing:step - fs,first-line-indent:(amount:fs*2,all:true),justify:true)
  show footnote.entry:set text(font:cn,size:fs)
  show footnote.entry:set par(first-line-indent:0pt,leading:step - fs,spacing:step - fs)
  let notes=if blind{()}else{
    ((if old{[\[基金项目\] ]}else{[基金项目：]},"funding"),
     (if old{[\[作者简介\] ]}else{[作者简介：]},"biography"),
     ([\#共同第一作者：],"joint_first"),
     (if old{[\[通讯作者\] ]}else{[\*通信作者：]},"contact")).filter(((_,k))=>m(k)!="" and (not old or k!="joint_first"))
  }
  let special=if notes.len()>0{footnote(numbering:_=>[],notes.map(((lab,k))=>[#lab#m(k)]).join(linebreak()))}
  plain([#meta.title#special],fs:if old{12pt}else{16pt},pitch:if old{23.4pt}else{27pt},weight:if old{"regular"}else{"bold"},edge:center)
  if notes.len()>0{counter(footnote).update(0)}
  bylines()
  abstract()
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  if m("title_en")!=""{v(6pt);plain(m("title_en"),weight:if old{"regular"}else{"bold"},edge:center)}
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
      block(sticky:true,above:if t.depth==1{7pt}else{4pt},below:3pt,plain([#if n!=[]{[#n#h(.999em)]}#t.body],weight:if old{"regular"}else{"bold"}))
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
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.45pt)},inset:(x:2.2pt,y:2.4pt),align:center)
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
      show block.where(above:.35em):v=>if v.body.func()==align{v}else if not old{
        plain([Fig. #num(f) #v.body],edge:center)
      }
      c
    })
    f
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let t=p.body
    let shown=t
    if t.func()==table{
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
        let count=head.children.len()
        let rest=t.children.slice(1)
        let numeric=x=>{
          let raw(v)=if v.func()==text{v.text}else if v.has("body"){raw(v.body)}else if v.has("children"){v.children.map(raw).join("")}else{""}
          raw(x).match(regex("^([−+\\-]?[0-9]+)([.][0-9]+)?([%‰])?$"))
        }
        let aligned=if not old and rest.len()>0{
          rest.enumerate().map(((i,x))=>{
            let col=calc.rem(i,count)
            let vals=rest.enumerate().filter(((j,_))=>calc.rem(j,count)==col).map(((_,v))=>numeric(v))
            if count>0 and vals.all(v=>v!=none){
              let part(v,i)=v.captures.at(i,default:none)
              let txt(v,i)=if part(v,i)==none{""}else{part(v,i)}
              let hit=numeric(x)
              context {
                let w=calc.max(..vals.map(v=>measure(txt(v,0)).width))
                let u=calc.max(..vals.map(v=>measure(txt(v,1)+txt(v,2)).width))
                box(width:w+u,[#box(width:w)[#align(right,txt(hit,0))]#box(width:u)[#align(left,[#txt(hit,1)#txt(hit,2)])]])
              }
            }else{x}
          })
        }else{rest}
        shown=table(columns:t.columns,align:t.at("align",default:center),inset:t.at("inset",default:(x:2.2pt,y:2.4pt)),stroke:t.at("stroke",default:(_,y)=>if y==0{(top:.8pt,bottom:.45pt)}),table.header(..head.children),..aligned)
      }
    }
    let whole=block(breakable:true,{
      p.caption
      if p.translated!=none{block(sticky:true,plain([Table #num(f) #p.translated],edge:center))}
      shown
      if p.note!=none{plain(p.note,edge:center)}
      p.footnotes
      for r in records("table_notes",num(f)){plain(r.last(),edge:center)}
    })
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  if not old and m("ethics")!="" and not blind{note([伦理审批：],"ethics")}
  body
  if s("appendix")!=[]{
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
  if not blind and s("acknowledgements")!=[]{plain([#strong[致谢：]#s("acknowledgements")])}
  if not old and not blind{
    note([生成式人工智能使用声明：],"aigc")
    note([利益冲突声明：],"conflict")
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    block(sticky:true,plain([参考文献],weight:if old{"regular"}else{"bold"},edge:center))
    manual-and-structured-bib(slots,entries:slots.bib_entries,leading:step - fs,entry-spacing:step - fs)
  }
}
