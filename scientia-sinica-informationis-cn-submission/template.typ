#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind; let get(k)=meta.at(k,default:"")
  let authors=if blind{()}else{meta.authors}
  let registry=meta.at("affiliations",default:()); let localized=registry.filter(a=>not repr(a).starts-with("\""))
  let had=registry.map(a=>if repr(a).starts-with("\""){a}else{a.at("name",default:"")}).filter(x=>x!="")
  let split-units(s)={
    if s==""{()}
    else if s in had{(s,)}
    else {
      let first=had.sorted(key:x=>0-x.len()).find(x=>s.starts-with(x+", "))
      if first==none{s.split("\n").filter(x=>x!="")}else{(first,)+split-units(s.slice(first.len() + 2))}
    }
  }
  let blocks(a)=split-units(a.at("affiliation",default:""))
  let units=authors.map(blocks).flatten().dedup()
  let face=zh-serif; let fmt(c,s:10.5pt,f:face,w:"regular")=text([#c],size:s,font:f,weight:w)
  let clear(body)=block(width:100%,{set par(first-line-indent:0pt,spacing:0pt);body})
  let ctr(c,s:9pt)=align(center,clear(fmt(c,s:s)))
  let cn=[中国科学 : 信息科学]; let bg=luma(202)
  let line-rule(th:.6pt)=line(length:100%,stroke:th)
  let nms(en)=if en{"name_en"}else{"name"}; let notes(en)=if en{"contribution_en"}else{"contribution_cn"}
  let mails=authors.filter(a=>a.at("corresponding",default:false)==true and a.at("email",default:"")!="")
  let emails=if mails.len()>0{mails}else if authors.len()==1 and authors.first().at("email",default:"")!=""{authors}else{()}
  let people(en:false)={
    let names=authors.filter(a=>a.at(nms(en),default:"")!="")
    if names.len()>0{
      clear({
        set text(font:if en{latin-serif}else{zh-kai},size:if en{10.5pt}else{14pt})
        set par(leading:4pt); let rendered=names.map(a=>{
          let ids=blocks(a).map(u=>str(units.position(w=>w==u) + 1))
          let corr=a.at("corresponding",default:false)==true; let markers=if units.len()>1{ids.join(",")}else{""}; let star=if corr{"*"}else{""}
          [#a.at(nms(en))#if markers!="" or corr{super(markers+star)}]
        })
        if en and rendered.len()>1{rendered.slice(0,-1).join([, ])+[ & ]+rendered.last()}else{rendered.join([, ])}
      })
      v(5pt)
      for (i,u) in units.enumerate(){
        let line-en=if en{
          let reg=localized.find(a=>a.at("name",default:"")==u and a.at("name_en",default:"")!="")
          let alt=names.find(a=>blocks(a)==(u,) and a.at("affiliation_en",default:"")!="")
          if reg!=none{reg.name_en}else if alt!=none{alt.affiliation_en}else{""}
        }else{u}
        if line-en!=""{
          let mark=if units.len()>1{str(i + 1)+". "}else{""}
          clear(fmt([#mark#if en{emph(line-en)}else{line-en}],s:if en{9pt}else{8pt}))
        }
      }
      if emails.len()>0{
        let mark=if mails.len()==0{[E-mail: ]}else if en{[#text("*") Corresponding author. E-mail: ]}else{[#text("*") 通信作者. E-mail: ]}
        clear(fmt([#mark#emails.map(a=>link("mailto:"+a.email,a.email)).join(", ")],s:if en{9pt}else{8pt}))
      }
      if get(notes(en))!=""{clear(fmt(get(notes(en)),s:9pt))}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let head=context if here().page()>1{
    align(right,fmt(cn,s:9pt));v(4pt);line-rule()
  }
  let foot=context if here().page()>1{align(right,fmt(counter(page).display(),s:9pt,f:latin-serif))}
  set page(width:210mm,height:280mm,margin:(left:26mm,right:24mm,top:36mm,bottom:22mm),
    header:head,header-ascent:11mm,footer:foot,footer-descent:4mm)
  set text(font:face,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5pt,spacing:5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,weight:"bold",size:10.5pt)
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:12pt,below:10pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:n=>str(n) + ")")
  show footnote.entry:set text(size:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):f=>block(above:8pt,below:8pt,f)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
      let first=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if first.starts-with("("){b}else{
        context ctr([Figure #f.caption.counter.display(f.numbering) #b.body])
      }
    }else{b}
    f
  }
  show figure.where(kind:table):f=>context{
    let c=f.body.at("children",default:()); let n=if f.caption!=none and f.numbering!=none{f.caption.counter.display(f.numbering)}else{[]}
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let num=h.children.len()
        let repeat=table.cell(colspan:num,inset:0pt,context if here().page()>f.location().page(){ctr([续表 #n])})
        block(breakable:t.children.len()>num*7,table(columns:(1fr,)*num,align:t.align,table.header(repeat,table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:.8pt)))
      }else{t}
    }
    block(breakable:true,above:7pt,below:7pt,if f.caption!=none and c.len()==2 and c.first().func()==table{
        f.caption
        {show align:_=>[];show block.where(above:.35em):b=>if b.body.func()!=align{
          block(sticky:true,above:2pt,width:100%,{set align(center);fmt([Table #n #b.body],s:9pt,f:latin-serif)})
        };c.last()}
        v(3pt);c.first()
        {show block:b=>if b.body.func()==align{b};c.last()}
    }else{f})
  }
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:3.2pt,y:2.6pt)); show table:set text(size:8.8pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt)
  move(dy:-13mm,clear({
    fmt(cn,s:9pt);v(4pt);line-rule(th:1pt);v(3pt)
    fmt([SCIENTIA SINICA Informationis],s:10pt,f:latin-serif)
    if get("special_topic")!="" or get("article_type")!=""{
      v(5pt)
      box(fill:bg,inset:(x:12pt,y:2pt),fmt([#get("special_topic")#if get("special_topic")!="" and get("article_type")!=""{[ · ]}#get("article_type")],s:12pt,f:zh-sans))
    }
  }))
  v(4mm);clear(fmt(meta.title,s:22pt,f:zh-sans,w:"bold"))
  if authors.len()>0{v(4mm);people()}
  if not blind and get("funding")!=""{v(4mm);clear(fmt(get("funding"),s:8pt))}
  if "abstract" in slots or meta.keywords_list.len()>0{
    v(7mm);line-rule();v(6pt)
    clear({
      set text(font:zh-fangsong,size:10.5pt)
      if "abstract" in slots{[#fmt([摘要],f:zh-sans,w:"bold")#h(1.1em)#slots.abstract]}
      if meta.keywords_list.len()>0{
        v(4pt);[#fmt([关键词],f:zh-sans,w:"bold")#h(1.1em)#meta.keywords_list.join(", ")]
      }
    })
    v(6pt);line-rule();v(4pt)
  }
  let envs=(theorem:[定理],lemma:[引理],proposition:[命题],corollary:[推论],definition:[定义],
    example:[例],remark:[注释],proof:[证明],algorithm:[算法])
  show ref:r=>{
    let el=r.element
    if el!=none and el.func()==figure and el.kind in envs.keys() and el.numbering!=none{
      let value=counter(figure.where(kind:el.kind)).at(el.location()); link(r.target,[#envs.at(el.kind) #numbering(el.numbering,..value)])
    }else{r}
  }
  show figure:f=>{
    if f.kind in envs.keys(){
      let kind=f.kind; let label=envs.at(kind)
      show strong:e=>{
        let width=e.body.at("children",default:())
        let head=width.at(0,default:[]).at("text",default:"")
        if width.len()>2 and head==upper(kind.first())+kind.slice(1){
          if kind=="proof"{strong(label)}else{
            let n=if f.numbering=="1"{width.at(2)}else{context counter(figure.where(kind:kind)).display(f.numbering)}
            strong([#label #n#width.slice(3).join()])
          }
        }else{e}
      }
      block(above:8pt,below:8pt,f)
    }else{f}
  }
  let body=slots.body.at("children",default:(slots.body,))
  let ap-heading(h)=h.func()==heading and h.depth==1 and (h.body==[附录] or regex("^附录[:： ]") in h.body.at("text",default:""))
  let start=body.position(ap-heading)
  if start==none{slots.body}else{body.slice(0,start).join()}
  if not blind and "acknowledgements" in slots{
    v(5mm);clear([#fmt([致谢],f:zh-sans,w:"bold")#h(1em)#fmt(slots.acknowledgements,f:zh-fangsong)])
  }
  if "supplements-note" in slots{
    v(5mm);clear([#fmt([补充材料],f:zh-sans,w:"bold")#h(1em)#fmt(slots.at("supplements-note"),f:zh-fangsong)])
  }
  if slots.bibliography!=none{
    v(4mm);heading(numbering:none)[参考文献]
    show block:b=>[ #b.body];render-bib(slots.bibliography,size:9pt,leading:3.5pt,entry-spacing:1pt,hanging-indent:2em)
  }
  if start!=none or "appendix" in slots{
    let native=slots.at("appendix",default:[])
    let ap=if start==none{native}else if native==[]{body.slice(start).join()}else{body.slice(start).join()+native}
    let children=ap.at("children",default:(ap,))
    let top(h)=h.func()==heading and h.depth==1; set text(size:9pt)
    let material(x)=repr(x)!="[]" and repr(x.func()) not in ("space","context","parbreak","linebreak")
    let first-material=children.position(material)
    let cuts=children.enumerate().filter(((i,h))=>first-material!=none and i>first-material and top(h)).map(p=>p.first())+(children.len(),)
    counter(heading).update(0); set heading(numbering:"A.1")
    show heading.where(level:1):h=>{show regex("^附录[:： ]"):_=>[];h}
    for (i,end) in cuts.enumerate(){
      let start=if i==0{0}else{cuts.at(i - 1)}; let piece=children.slice(start,end)
      let prefix(n)=numbering("A",i + 1)+str(n)
      counter(figure.where(kind:image)).update(0); counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0); counter(figure.where(kind:"algorithm")).update(0)
      show figure.where(kind:"algorithm"):set figure(numbering:prefix)
      show figure.where(kind:image):set figure(numbering:prefix)
      show figure.where(kind:table):set figure(numbering:prefix)
      set math.equation(numbering:n=>[(#prefix(n))])
      if not piece.any(top){heading([附录])}; piece.join()
    }
  }
  if get("title_en")!="" or "abstract-en" in slots{
    v(6mm); set text(font:latin-serif,lang:"en",size:9pt)
    let english-head={
      if get("title_en")!=""{clear(fmt(get("title_en"),s:15pt,f:latin-serif,w:"bold"))}
      if authors.any(a=>a.at("name_en",default:"")!=""){v(3mm);people(en:true)}
    }
    context if measure(english-head,width:160mm).height < 150mm{
      block(breakable:false,sticky:true,english-head)
    }else{english-head}
    if "abstract-en" in slots{v(8pt);clear([#strong[Abstract]#h(.7em)#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0{v(5pt);clear([#strong[Keywords]#h(.7em)#meta.keywords_en_list.join(", ")])}
  }
}
